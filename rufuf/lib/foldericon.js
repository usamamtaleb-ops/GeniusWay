'use strict';
// Folder icons the Windows way: an .ico inside the folder and a desktop.ini naming it.
// Explorer shows it too, and it stays with the folder when it is moved.
const fs = require('fs/promises');
const path = require('path');
const crypto = require('crypto');
const { execFile } = require('child_process');

const INI = 'desktop.ini';
const SHELL = '.shellclassinfo';
const OURS = 'rufuf';
const ICON_KEY = /^\s*(IconResource|IconFile|IconIndex)\s*=/i;
const win = process.platform === 'win32';

// ANSI files go through latin1, which keeps every byte as it was.
function decode(buf) {
  if (buf[0] === 0xff && buf[1] === 0xfe) return { text: buf.toString('utf16le', 2), enc: 'utf16le', bom: Buffer.from([0xff, 0xfe]) };
  if (buf[0] === 0xef && buf[1] === 0xbb && buf[2] === 0xbf) return { text: buf.toString('utf8', 3), enc: 'utf8', bom: Buffer.from([0xef, 0xbb, 0xbf]) };
  return { text: buf.toString('latin1'), enc: 'latin1', bom: Buffer.alloc(0) };
}

function parse(text) {
  const sections = [{ name: null, head: null, lines: [] }];
  for (const line of text.split(/\r?\n/)) {
    const m = /^\s*\[(.+?)\]\s*$/.exec(line);
    if (m) sections.push({ name: m[1].toLowerCase(), head: line, lines: [] });
    else if (line.trim()) sections.at(-1).lines.push(line);
  }
  return sections;
}
const print = (sections) => sections
  .filter((s) => s.lines.length)
  .map((s) => [...(s.head ? [s.head] : []), ...s.lines].join('\r\n') + '\r\n').join('');
const value = (s, key) => {
  const l = s?.lines.find((x) => x.toLowerCase().startsWith(key.toLowerCase() + '='));
  return l && l.slice(key.length + 1).trim();
};

/** The icon the folder had before is remembered, so that clearing brings it back. */
function withIcon(text, { file, id, color }) {
  const sections = parse(text);
  let shell = sections.find((s) => s.name === SHELL);
  if (!shell) sections.push(shell = { name: SHELL, head: '[.ShellClassInfo]', lines: [] });
  let ours = sections.find((s) => s.name === OURS);
  const before = ours
    ? ours.lines.filter((l) => l.startsWith('Before='))
    : shell.lines.filter((l) => ICON_KEY.test(l)).map((l) => 'Before=' + l);
  if (!ours) sections.push(ours = { name: OURS, head: '[Rufuf]', lines: [] });
  shell.lines = [...shell.lines.filter((l) => !ICON_KEY.test(l)), `IconResource=${file},0`];
  ours.lines = [`Icon=${id}`, `Color=${color}`, `File=${file}`, ...before];
  return print(sections);
}
function withoutIcon(text) {
  const sections = parse(text);
  const ours = sections.find((s) => s.name === OURS);
  if (!ours) return text;
  const shell = sections.find((s) => s.name === SHELL);
  const before = ours.lines.filter((l) => l.startsWith('Before=')).map((l) => l.slice(7));
  if (shell) shell.lines = [...shell.lines.filter((l) => !ICON_KEY.test(l)), ...before];
  return print(sections.filter((s) => s !== ours));
}

async function readIni(dir) {
  try { return decode(await fs.readFile(path.join(dir, INI))); } catch (e) {
    if (e.code === 'ENOENT') return { text: '', enc: 'latin1', bom: Buffer.alloc(0) };
    throw e;
  }
}
const oursIn = (text) => {
  const s = parse(text).find((x) => x.name === OURS);
  const file = value(s, 'File');
  return s && { id: value(s, 'Icon'), color: value(s, 'Color'), file: /^rufuf-[0-9a-f]+\.ico$/.test(file) ? file : null };
};
async function readFolderIcon(dir) {
  try {
    const o = oursIn((await readIni(dir)).text);
    return o && /^#[0-9a-f]{6}$/i.test(o.color) ? { id: o.id, color: o.color } : null;
  } catch { return null; }
}

/** An .ico holding PNG pictures: [{ size, png }]. */
function makeIco(images) {
  const head = Buffer.alloc(6 + 16 * images.length);
  head.writeUInt16LE(1, 2);
  head.writeUInt16LE(images.length, 4);
  let offset = head.length;
  images.forEach(({ size, png }, i) => {
    const o = 6 + 16 * i;
    head[o] = head[o + 1] = size === 256 ? 0 : size;
    head.writeUInt16LE(1, o + 4);
    head.writeUInt16LE(32, o + 6);
    head.writeUInt32LE(png.length, o + 8);
    head.writeUInt32LE(offset, o + 12);
    offset += png.length;
  });
  return Buffer.concat([head, ...images.map((x) => x.png)]);
}

const system32 = (exe) => path.join(process.env.SystemRoot || 'C:\\Windows', 'System32', exe);
const run = (exe, args, env) => new Promise((resolve, reject) => {
  execFile(exe, args, { windowsHide: true, env: { ...process.env, ...env } }, (err) => (err ? reject(err) : resolve()));
});
const attrib = async (...args) => { if (win) await run(system32('attrib.exe'), args); };

/** Tells open Explorer windows to redraw the folder now rather than at the next restart. */
async function notifyExplorer(dirs) {
  if (!win || !dirs.length) return;
  const script = `$t = Add-Type -PassThru -Name S -Namespace R -MemberDefinition '[DllImport("shell32.dll", CharSet=CharSet.Unicode)] public static extern void SHChangeNotify(int e, uint f, string a, IntPtr b);'
foreach ($d in ($env:RUFUF_DIRS -split '\\|')) { $t::SHChangeNotify(0x2000, 0x1005, $d, [IntPtr]::Zero) }`;
  await run(system32('WindowsPowerShell\\v1.0\\powershell.exe'), ['-NoProfile', '-NonInteractive', '-Command', script], { RUFUF_DIRS: dirs.join('|') }).catch(() => {});
}

async function writeIni(dir, ini, text) {
  const p = path.join(dir, INI);
  // Windows refuses to overwrite a hidden system file, so the flags come off first.
  await attrib('-s', '-h', p).catch(() => {});
  if (!text) { await fs.rm(p, { force: true }); return; }
  await fs.writeFile(p, Buffer.concat([ini.bom, Buffer.from(text, ini.enc)]));
  await attrib('+s', '+h', p);
}

async function setFolderIcon(dir, { id, color, images }) {
  if (!/^[\w-]+$/.test(id) || !/^#[0-9a-f]{6}$/i.test(color)) throw new Error('bad icon');
  const ico = makeIco(images);
  // A new name for each picture: Explorer caches icons by file name.
  const file = `rufuf-${crypto.createHash('sha1').update(ico).digest('hex').slice(0, 10)}.ico`;
  const ini = await readIni(dir);
  const old = oursIn(ini.text)?.file;
  if (old !== file) await fs.writeFile(path.join(dir, file), ico);
  await attrib('+h', path.join(dir, file));
  await writeIni(dir, ini, withIcon(ini.text, { file, id, color }));
  if (old && old !== file) await fs.rm(path.join(dir, old), { force: true });
  await attrib('+r', dir); // Explorer reads desktop.ini only in folders marked read-only
}

async function clearFolderIcon(dir) {
  const ini = await readIni(dir);
  const ours = oursIn(ini.text);
  if (!ours) return;
  const text = withoutIcon(ini.text);
  await writeIni(dir, ini, text);
  if (ours.file) await fs.rm(path.join(dir, ours.file), { force: true });
  if (!text) await attrib('-r', dir);
}

module.exports = { setFolderIcon, clearFolderIcon, readFolderIcon, notifyExplorer, withIcon, withoutIcon, makeIco };
