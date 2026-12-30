'use strict';
// Sorts the files of the downloads folder into one folder per type. Moves only:
// nothing is deleted or replaced, and the last tidy can be undone.
const fs = require('fs/promises');
const fsSync = require('fs');
const path = require('path');
const { categoryOf, extOf } = require('./categories');
const { freeName, exists } = require('./files');

const FOLDERS = {
  image: 'صور', word: 'وورد ونصوص', pdf: 'PDF', excel: 'إكسل', slides: 'عروض',
  video: 'فيديو', audio: 'صوتيات', archive: 'ملفات مضغوطة', program: 'برامج',
};
const UNFINISHED = /\.(crdownload|part|partial|tmp|download|opdownload|!ut|!qb|aria2)$/i;
const folderFor = (name) => FOLDERS[/^(exe|msi|msix|appx)$/.test(extOf(name)) ? 'program' : categoryOf(name)];

/** Which files would move, and where. `quiet` is how long a file must have been left alone. */
async function plan(dir, { since = 0, quiet = 10_000, now = Date.now() } = {}) {
  const moves = [];
  let pending = false;
  const names = await fs.readdir(dir);
  const busy = new Set(names.filter((n) => UNFINISHED.test(n)).map((n) => n.replace(UNFINISHED, '')));
  for (const name of names) {
    const folder = !UNFINISHED.test(name) && !/^[.~]|^desktop\.ini$/i.test(name) && folderFor(name);
    if (!folder || busy.has(name)) continue;
    const from = path.join(dir, name);
    let st;
    try { st = await fs.lstat(from); } catch { continue; }
    if (!st.isFile() || st.size === 0) continue; // browsers put an empty file down first
    if (st.birthtimeMs < since) continue;
    if (now - Math.max(st.birthtimeMs, st.ctimeMs, st.mtimeMs) < quiet) { pending = true; continue; }
    moves.push({ from, folder, name });
  }
  return { moves, pending };
}

async function move(from, to) {
  await fs.mkdir(path.dirname(to), { recursive: true });
  const target = await freeName(to);
  await fs.rename(from, target);
  return target;
}
async function tidy(dir, moves) {
  const done = [], failed = [];
  for (const m of moves) {
    try { done.push({ from: m.from, to: await move(m.from, path.join(dir, m.folder, m.name)) }); } catch { failed.push(m.from); } // still open somewhere
  }
  return { done, failed };
}
async function undo(done) {
  const failed = [];
  for (const { from, to } of [...done].reverse()) {
    try {
      if (await exists(from)) throw new Error('taken');
      await fs.rename(to, from);
      await fs.rmdir(path.dirname(to)).catch(() => {}); // only succeeds when empty
    } catch { failed.push(to); }
  }
  return { failed };
}

/** Tidies files that arrive after `since`, once their download has finished. */
class AutoTidy {
  constructor(dir, since, onDone) { Object.assign(this, { dir, since, onDone }); }
  start() {
    try {
      this.watcher = fsSync.watch(this.dir, () => this.later());
      this.watcher.on('error', () => {});
    } catch { /* the folder is missing */ }
    this.later();
  }
  stop() { this.watcher?.close(); clearTimeout(this.timer); this.stopped = true; }
  later(ms = 4000) { if (this.stopped) return; clearTimeout(this.timer); this.timer = setTimeout(() => this.sweep(), ms); }
  async sweep() {
    try {
      const { moves, pending } = await plan(this.dir, { since: this.since });
      if (this.stopped) return;
      const r = await tidy(this.dir, moves);
      if (r.done.length) this.onDone(r.done);
      if (pending) this.later(8000); else if (r.failed.length) this.later(60_000);
    } catch { this.later(60_000); }
  }
}
module.exports = { plan, tidy, undo, AutoTidy };
