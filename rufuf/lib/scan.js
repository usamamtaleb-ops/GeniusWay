'use strict';
const fs = require('fs/promises');
const path = require('path');
const { categoryOf } = require('./categories');
const { readFolderIcon } = require('./foldericon');

// Never walked into: system and program folders, where files are not the user's own.
const SKIP = new Set([
  '$recycle.bin', 'system volume information', 'windows', 'program files', 'program files (x86)',
  'programdata', 'appdata', 'recovery', 'perflogs', 'node_modules', '.git', '$windows.~bt', 'windows.old',
]);
const HIDDEN_FILES = /^(desktop\.ini|thumbs\.db|ntuser\..*|\.ds_store|~\$.*|\..*)$/i;

// A file whose content is only in OneDrive takes no space on the disk.
// Reading it would download it, so it is listed but never opened by us.
const isCloudOnly = (st) => st.size >= 4096 && st.blocks === 0;

async function entryFor(dir, d) {
  if (HIDDEN_FILES.test(d.name)) return null;
  const p = path.join(dir, d.name);
  let st;
  try { st = await fs.lstat(p); } catch { return null; }
  if (st.isSymbolicLink()) return null; // links and junctions would be counted twice
  if (st.isDirectory()) {
    if (SKIP.has(d.name.toLowerCase())) return null;
    return { p, name: d.name, cat: 'folder', size: 0, mtime: st.mtimeMs };
  }
  if (!st.isFile()) return null;
  const e = { p, name: d.name, cat: categoryOf(d.name), size: st.size, mtime: st.mtimeMs, btime: st.birthtimeMs };
  if (isCloudOnly(st)) e.cloud = true;
  return e;
}

async function readDir(dir) {
  const dirents = await fs.readdir(dir, { withFileTypes: true });
  const out = [];
  for (let i = 0; i < dirents.length; i += 64) {
    out.push(...await Promise.all(dirents.slice(i, i + 64).map((d) => entryFor(dir, d))));
  }
  return out.filter(Boolean);
}

/** The direct children of one folder. Throws if the folder itself can't be read. */
async function listDir(dir) {
  const entries = await readDir(dir);
  await Promise.all(entries.filter((e) => e.cat === 'folder').map(async (e) => {
    const icon = await readFolderIcon(e.p);
    if (icon) e.icon = icon;
  }));
  return entries;
}

/** Everything under the roots. Folders are reported only directly under a root. */
async function walk(roots, { onBatch, cancelled = () => false }) {
  const unreadable = [];
  const seen = new Set();
  const queue = roots.map((r) => ({ dir: path.resolve(r), top: true }));
  while (queue.length && !cancelled()) {
    const { dir, top } = queue.pop();
    const key = process.platform === 'win32' ? dir.toLowerCase() : dir;
    if (seen.has(key)) continue; // a root may sit inside another root
    seen.add(key);
    let entries;
    try { entries = await (top ? listDir(dir) : readDir(dir)); } catch { unreadable.push(dir); continue; }
    for (const e of entries) if (e.cat === 'folder') queue.push({ dir: e.p, top: false });
    onBatch(top ? entries : entries.filter((e) => e.cat !== 'folder'));
  }
  return { unreadable };
}

module.exports = { walk, listDir, SKIP, isCloudOnly };
