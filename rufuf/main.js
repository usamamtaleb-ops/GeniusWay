'use strict';
process.env.UV_THREADPOOL_SIZE ||= '16';
const { app, BrowserWindow, dialog, ipcMain, protocol, shell, Menu } = require('electron');
const { Worker } = require('worker_threads');
const fs = require('fs');
const path = require('path');
const { Pictures } = require('./lib/pictures');
const { verifyDeletion } = require('./lib/duplicates');
const { setFolderIcon, clearFolderIcon, notifyExplorer } = require('./lib/foldericon');

if (process.env.RUFUF_DATA) app.setPath('userData', process.env.RUFUF_DATA); // used by the tests
protocol.registerSchemesAsPrivileged([{ scheme: 'picture', privileges: { standard: true, secure: true } }]);

let win, settings;
let groups = new Map(); // the last duplicate search, so deletions are checked against it

const settingsFile = () => path.join(app.getPath('userData'), 'settings.json');
function loadSettings() {
  try { settings = JSON.parse(fs.readFileSync(settingsFile(), 'utf8')); } catch { settings = {}; }
  if (!Array.isArray(settings.home)) {
    settings.home = ['desktop', 'documents', 'downloads', 'pictures', 'videos', 'music']
      .map((n) => { try { return app.getPath(n); } catch { return null; } })
      .filter((p) => p && fs.existsSync(p) && p !== app.getPath('home'));
  }
}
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

function wire(startTarget) {
  handle('start', () => {
    const t = startTarget;
    startTarget = null;
    const drives = process.platform !== 'win32' ? ['/'] : 'CDEFGHIJKLMNOPQRSTUVWXYZ'.split('').map((d) => d + ':\\').filter((d) => fs.existsSync(d));
    return { target: t, home: settings.home, drives, sep: path.sep };
  });
  handle('list', (id, dir) => work(id, { type: 'list', dir }));
  handle('walk', (id) => work(id, { type: 'walk', roots: settings.home }, (_, data) => emit('batch', id, data)));
  handle('dupes', async (id, roots) => {
    const r = await work(id, { type: 'dupes', roots: roots || settings.home }, (_, data) => emit('progress', id, data));
    if (r.data) groups = new Map(r.data.map((g) => [g.id, g]));
    return r;
  });
  handle('cancel', (id) => worker.postMessage({ id, type: 'cancel' }));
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
  win.once('ready-to-show', () => win.show());
  win.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
  win.webContents.on('will-navigate', (e) => e.preventDefault()); // e.g. a file dropped on the window
  win.loadFile(path.join(__dirname, 'ui', 'index.html'));
}

if (!app.requestSingleInstanceLock()) app.quit();
else {
  app.on('second-instance', (_, argv, cwd) => {
    if (!win) return;
    if (win.isMinimized()) win.restore();
    win.focus();
    const t = targetFrom(argv, cwd);
    if (t) emit('open-target', t);
  });
  app.on('window-all-closed', () => app.quit());
  app.whenReady().then(() => {
    app.setAppUserModelId('com.geniusway.rufuf');
    Menu.setApplicationMenu(null);
    loadSettings();
    const pictures = new Pictures(path.join(app.getPath('userData'), 'thumbs'));
    protocol.handle('picture', (r) => pictures.respond(r));
    startWorker();
    wire(targetFrom(process.argv, process.cwd()));
    createWindow();
  });
}
