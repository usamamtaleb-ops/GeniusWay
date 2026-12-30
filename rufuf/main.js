'use strict';
process.env.UV_THREADPOOL_SIZE ||= '16';
const { app, BrowserWindow, dialog, ipcMain, protocol, shell, Menu, Tray, nativeImage } = require('electron');
const { Worker } = require('worker_threads');
const fs = require('fs');
const path = require('path');
const { Pictures } = require('./lib/pictures');
const { verifyDeletion } = require('./lib/duplicates');
const { plan, tidy, undo, AutoTidy } = require('./lib/tidy');
const { setFolderIcon, clearFolderIcon, notifyExplorer } = require('./lib/foldericon');

if (process.env.RUFUF_DATA) app.setPath('userData', process.env.RUFUF_DATA); // used by the tests
app.commandLine.appendSwitch('disable-component-update'); // nothing here needs Google's servers
protocol.registerSchemesAsPrivileged([{ scheme: 'picture', privileges: { standard: true, secure: true, stream: true } }]);

let win, settings, pictures, tray, auto, quitting = false;
const groups = new Map(); // the last searches for copies, so deletions are checked against them

const settingsFile = () => path.join(app.getPath('userData'), 'settings.json');
function loadSettings() {
  try { settings = JSON.parse(fs.readFileSync(settingsFile(), 'utf8')); } catch { settings = {}; }
  if (!Array.isArray(settings.home)) {
    settings.home = ['desktop', 'documents', 'downloads', 'pictures', 'videos', 'music']
      .map((n) => { try { return app.getPath(n); } catch { return null; } })
      .filter((p) => p && fs.existsSync(p) && p !== app.getPath('home'));
  }
}
const downloads = () => settings.tidy?.dir || app.getPath('downloads');
const saveSettings = () => fs.writeFileSync(settingsFile(), JSON.stringify(settings, null, 2));

/** The file or folder Windows asked us to open, if any. */
function targetFrom(argv, cwd) {
  for (const a of argv.slice(1).reverse()) {
    if (a.startsWith('-')) continue;
    const p = path.resolve(cwd, a);
    if (p === app.getAppPath()) continue; // `electron .` during development
    try { return { p, folder: fs.statSync(p).isDirectory() }; } catch { /* not a path */ }
  }
  return null;
}

const jobs = new Map();
let worker;
function startWorker() {
  worker = new Worker(path.join(__dirname, 'lib', 'worker.js'));
  worker.on('message', ({ id, event, data }) => {
    const job = jobs.get(id);
    if (!job) return;
    if (event === 'done' || event === 'error') { jobs.delete(id); job[event](data); } else job.on(event, data);
  });
  worker.on('error', (e) => {
    for (const j of jobs.values()) j.error(String(e));
    jobs.clear();
    startWorker();
  });
}
/** Heavy reading gets its own worker, which can be stopped at any moment. */
function workAlone(id, msg, on) {
  return new Promise((resolve) => {
    const w = new Worker(path.join(__dirname, 'lib', 'worker.js'));
    const end = (r) => { alone.delete(id); w.terminate(); resolve(r); };
    alone.set(id, () => end({ data: { stopped: true } }));
    w.on('message', ({ event, data }) => { if (event === 'done') end({ data }); else if (event === 'error') end({ error: data }); else on(event, data); });
    w.on('error', (e) => end({ error: String(e) }));
    w.postMessage({ id, ...msg });
  });
}
const alone = new Map();
const stopped = new Set();
const work = (id, msg, on = () => {}) => new Promise((resolve) => {
  jobs.set(id, { done: (data) => resolve({ data }), error: (error) => resolve({ error }), on });
  worker.postMessage({ id, ...msg });
});

function handle(name, fn) {
  ipcMain.handle(name, (e, ...args) => {
    if (e.senderFrame !== win.webContents.mainFrame) throw new Error('unexpected sender');
    return fn(...args);
  });
}
const emit = (...args) => { if (!win.isDestroyed()) win.webContents.send(...args); };

async function trash(paths) {
  const gone = [], failed = [];
  for (const p of paths) {
    try { await shell.trashItem(path.resolve(p)); gone.push(p); } catch { failed.push(p); }
  }
  return { gone, failed };
}

async function similar(id, roots, progress) {
  const list = await work(id, { type: 'pictures', roots }, progress);
  if (!list.data) return list;
  const ready = [];
  let next = 0, done = 0;
  const take = async () => {
    while (next < list.data.length && !stopped.has(id)) {
      const entry = list.data[next++];
      try {
        const { w, h, features } = await pictures.features(entry.p);
        ready.push({ entry: { ...entry, w, h }, features });
      } catch { /* a picture that can't be opened can't be compared */ }
      progress('progress', { stage: 'look', done: ++done, total: list.data.length });
    }
  };
  await Promise.all([take(), take(), take(), take()]);
  if (stopped.has(id)) return { data: null };
  return workAlone(id, { type: 'cluster', pictures: ready }, () => {});
}

function rememberTidy(done) { settings.tidy = { ...settings.tidy, last: done }; saveSettings(); }
const showWindow = () => { if (win.isMinimized()) win.restore(); win.show(); win.focus(); };
/** Automatic tidying needs the program to stay on: beside the clock, and from sign-in. */
function applyAuto() {
  const on = !!settings.tidy?.auto;
  auto?.stop();
  auto = null;
  if (app.isPackaged && !process.env.RUFUF_DATA) app.setLoginItemSettings({ openAtLogin: on, args: ['--hidden'] });
  if (!on) { tray?.destroy(); tray = null; return; }
  auto = new AutoTidy(downloads(), settings.tidy.since, (done) => { rememberTidy(done); emit('tidied', done.length); });
  auto.start();
  if (tray) return;
  try {
    tray = new Tray(nativeImage.createFromPath(path.join(__dirname, 'ui', 'icon.png')).resize({ width: 32, height: 32 }));
    tray.setToolTip('رفوف: يرتب التنزيلات');
    tray.on('click', showWindow);
    tray.setContextMenu(Menu.buildFromTemplate([{ label: 'فتح رفوف', click: showWindow }, { label: 'خروج', click: () => { quitting = true; app.quit(); } }]));
  } catch { tray = null; }
}

function wire(startTarget) {
  handle('start', () => {
    const t = startTarget;
    startTarget = null;
    const drives = process.platform !== 'win32' ? ['/'] : 'CDEFGHIJKLMNOPQRSTUVWXYZ'.split('').map((d) => d + ':\\').filter((d) => fs.existsSync(d));
    return { target: t, home: settings.home, drives, sep: path.sep };
  });
  handle('list', (id, dir) => work(id, { type: 'list', dir }));
  handle('walk', (id, roots) => work(id, { type: 'walk', roots: roots || settings.home }, (_, data) => emit('batch', id, data)));
  handle('dupes', async (id, roots, kind) => {
    const progress = (_, data) => emit('progress', id, data);
    roots ||= settings.home;
    const r = kind === 'similar' ? await similar(id, roots, progress) : await work(id, { type: 'dupes', roots }, progress);
    stopped.delete(id);
    if (r.data) {
      for (const k of groups.keys()) if (k.startsWith(kind)) groups.delete(k);
      r.data.forEach((g, i) => { g.id = kind + i; groups.set(g.id, g); });
    }
    return r;
  });
  handle('cancel', (id) => { stopped.add(id); alone.get(id)?.(); worker.postMessage({ id, type: 'cancel' }); });
  handle('usage', (id, dir) => work(id, { type: 'usage', dir }, (_, data) => emit('progress', id, data)));
  handle('usage-dir', (id, dir) => work(id, { type: 'usage-dir', dir }));
  handle('usage-removed', (id, p, size) => work(id, { type: 'usage-removed', p, size }));
  handle('search', (id, roots, query) => workAlone(id, { type: 'search', roots: roots || settings.home, query, cache: path.join(app.getPath('userData'), 'text') },
    (event, data) => emit(event === 'hit' ? 'hit' : 'progress', id, data)));
  handle('text', (id, p) => workAlone(id, { type: 'text', p }, () => {}));
  handle('read', async (p) => {
    if ((await fs.promises.stat(p)).size > 300 * 1024 * 1024) throw new Error('too large');
    return fs.promises.readFile(p);
  });
  handle('to-jpg', async (id, paths) => {
    const made = [], failed = [];
    for (const p of paths) {
      if (stopped.delete(id)) break;
      try { made.push(await pictures.toJpg(p)); } catch { failed.push(p); }
      emit('progress', id, { stage: 'convert', done: made.length + failed.length, total: paths.length });
    }
    return { made, failed };
  });
  handle('tidy-plan', async () => ({ dir: downloads(), auto: !!settings.tidy?.auto, canUndo: !!settings.tidy?.last?.length, ...await plan(downloads(), { quiet: 0 }) }));
  handle('tidy', async () => {
    const r = await tidy(downloads(), (await plan(downloads(), { quiet: 0 })).moves);
    if (r.done.length) rememberTidy(r.done);
    return r;
  });
  handle('tidy-undo', async () => {
    const r = await undo(settings.tidy?.last || []);
    rememberTidy([]);
    return r;
  });
  handle('tidy-auto', (on) => { settings.tidy = { ...settings.tidy, auto: on, since: Date.now() }; saveSettings(); applyAuto(); });
  handle('trash', trash);
  handle('trash-dupes', async (picks) => {
    const total = { gone: [], failed: [] };
    for (const { id, paths } of picks) {
      const g = groups.get(id);
      if (!g) { total.failed.push(...paths); continue; }
      const ok = await verifyDeletion(g, paths);
      const r = await trash(ok);
      g.files = g.files.filter((f) => !r.gone.includes(f.p));
      total.gone.push(...r.gone);
      total.failed.push(...paths.filter((p) => !r.gone.includes(p)));
    }
    return total;
  });
  handle('open', (p) => shell.openPath(p));
  handle('reveal', (p) => shell.showItemInFolder(p));
  handle('pick-folder', async () => (await dialog.showOpenDialog(win, { properties: ['openDirectory'] })).filePaths[0] || null);
  handle('set-home', (dirs) => { settings.home = dirs; saveSettings(); });
  handle('set-icons', async (items) => {
    const failed = [];
    for (const { dir, icon } of items) {
      try {
        if (icon) await setFolderIcon(dir, { ...icon, images: icon.images.map((i) => ({ size: i.size, png: Buffer.from(i.png) })) });
        else await clearFolderIcon(dir);
      } catch { failed.push(dir); }
    }
    notifyExplorer(items.map((i) => i.dir).filter((d) => !failed.includes(d)));
    return { failed };
  });
}

function createWindow() {
  win = new BrowserWindow({
    width: 1240, height: 820, minWidth: 720, minHeight: 480, title: 'رفوف', show: false,
    backgroundColor: '#e9eef0', icon: path.join(__dirname, 'ui', 'icon.png'),
    webPreferences: { preload: path.join(__dirname, 'preload.js'), spellcheck: false },
  });
  const hidden = process.argv.includes('--hidden') && settings.tidy?.auto;
  win.once('ready-to-show', () => { if (!hidden) win.show(); });
  win.on('close', (e) => { if (tray && !quitting) { e.preventDefault(); win.hide(); } });
  win.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
  win.webContents.on('will-navigate', (e) => e.preventDefault()); // e.g. a file dropped on the window
  win.loadFile(path.join(__dirname, 'ui', 'index.html'));
}

if (!app.requestSingleInstanceLock()) app.quit();
else {
  app.on('second-instance', (_, argv, cwd) => {
    if (!win) return;
    showWindow();
    const t = targetFrom(argv, cwd);
    if (t) emit('open-target', t);
  });
  app.on('before-quit', () => { quitting = true; });
  app.on('window-all-closed', () => app.quit());
  app.whenReady().then(() => {
    app.setAppUserModelId('com.geniusway.rufuf');
    Menu.setApplicationMenu(null);
    loadSettings();
    pictures = new Pictures(path.join(app.getPath('userData'), 'thumbs'));
    protocol.handle('picture', (r) => pictures.respond(r));
    startWorker();
    wire(targetFrom(process.argv, process.cwd()));
    createWindow();
    applyAuto();
  });
}
