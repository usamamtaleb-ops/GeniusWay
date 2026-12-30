'use strict';
const fs = require('fs/promises');
const path = require('path');
const { SKIP, isCloudOnly } = require('./scan');

const isSystem = (p) => p.split(/[\\/]/).some((s) => SKIP.has(s.toLowerCase())) || /[\\/](pagefile|hiberfil|swapfile)\.sys$/i.test(p);

/** Adds up everything under a folder: the size of each folder inside it, and the largest files. */
class Usage {
  constructor(root) { this.root = path.resolve(root); this.dirs = new Map(); this.big = []; this.files = 0; this.bytes = 0; this.unreadable = 0; }

  async measure({ onProgress = () => {}, cancelled = () => false } = {}) {
    const queue = [this.root], order = [];
    const visit = async (dir) => {
      let own = 0;
      const kids = [];
      let dirents;
      try { dirents = await fs.readdir(dir); } catch { this.unreadable++; dirents = []; }
      for (let i = 0; i < dirents.length; i += 64) {
        await Promise.all(dirents.slice(i, i + 64).map(async (name) => {
          const p = path.join(dir, name);
          let st;
          try { st = await fs.lstat(p); } catch { return; }
          if (st.isSymbolicLink()) return;
          if (st.isDirectory()) { kids.push(p); return; }
          if (!st.isFile() || isCloudOnly(st)) return;
          own += st.size;
          this.files++; this.bytes += st.size;
          this.keepBig({ p, name, size: st.size, mtime: st.mtimeMs });
        }));
      }
      this.dirs.set(dir, own);
      order.push(dir);
      queue.push(...kids);
      onProgress({ stage: 'measure', done: this.files, bytes: this.bytes });
    };
    // Several folders at once: most of the time is spent waiting for the disk.
    const running = new Set();
    while ((queue.length || running.size) && !cancelled()) {
      while (queue.length && running.size < 12) {
        const job = visit(queue.pop()).finally(() => running.delete(job));
        running.add(job);
      }
      await Promise.race(running);
    }
    await Promise.all(running);
    if (cancelled()) return null;
    // A folder is always finished before the folders inside it, so going backwards adds children first.
    for (const d of order.reverse()) if (d !== this.root) this.dirs.set(path.dirname(d), this.dirs.get(path.dirname(d)) + this.dirs.get(d));
    this.big = this.big.sort((a, b) => b.size - a.size).slice(0, 100).map((f) => ({ ...f, system: isSystem(f.p) }));
    return this.summary();
  }

  keepBig(f) {
    if (f.size < (this.floor || 0)) return;
    this.big.push(f);
    if (this.big.length > 400) {
      this.big = this.big.sort((a, b) => b.size - a.size).slice(0, 100);
      this.floor = this.big[99].size;
    }
  }

  summary() { return { root: this.root, total: this.dirs.get(this.root), files: this.files, unreadable: this.unreadable, big: this.big }; }

  /** What one folder holds, largest first. */
  async children(dir) {
    const list = [];
    for (const name of await fs.readdir(dir)) {
      const p = path.join(dir, name);
      if (this.dirs.has(p)) { list.push({ p, name, folder: true, size: this.dirs.get(p), system: isSystem(p) }); continue; }
      try {
        const st = await fs.lstat(p);
        if (st.isFile() && !isCloudOnly(st)) list.push({ p, name, size: st.size, mtime: st.mtimeMs, system: isSystem(p) });
      } catch { /* gone or locked */ }
    }
    return { total: this.dirs.get(dir) || 0, items: list.sort((a, b) => b.size - a.size).slice(0, 300) };
  }

  /** After a deletion, so the sizes stay right without measuring again. */
  remove(p, size) {
    for (const d of [...this.dirs.keys()]) if (d === p || d.startsWith(p + path.sep)) this.dirs.delete(d);
    for (let d = path.dirname(p); this.dirs.has(d); d = path.dirname(d)) {
      this.dirs.set(d, Math.max(0, this.dirs.get(d) - size));
      if (d === this.root) break;
    }
    this.big = this.big.filter((f) => f.p !== p && !f.p.startsWith(p + path.sep));
  }
}
module.exports = { Usage };
