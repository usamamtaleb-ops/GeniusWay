'use strict';
const fs = require('fs/promises');
const crypto = require('crypto');
const path = require('path');

const EDGE = 64 * 1024;

async function hashEdges(p, size) {
  const f = await fs.open(p, 'r');
  try {
    const h = crypto.createHash('sha256');
    const buf = Buffer.alloc(EDGE);
    const first = await f.read(buf, 0, EDGE, 0);
    h.update(buf.subarray(0, first.bytesRead));
    if (size > EDGE) {
      const last = await f.read(buf, 0, EDGE, Math.max(EDGE, size - EDGE));
      h.update(buf.subarray(0, last.bytesRead));
    }
    return h.digest('hex');
  } finally { await f.close(); }
}

async function hashAll(p, onBytes, cancelled) {
  const f = await fs.open(p, 'r');
  try {
    const h = crypto.createHash('sha256');
    const buf = Buffer.alloc(1024 * 1024);
    for (;;) {
      if (cancelled()) return null;
      const { bytesRead } = await f.read(buf, 0, buf.length, null);
      if (!bytesRead) break;
      h.update(buf.subarray(0, bytesRead));
      onBytes(bytesRead);
    }
    return h.digest('hex');
  } finally { await f.close(); }
}

const groupBy = (items, key) => {
  const m = new Map();
  for (const it of items) {
    const k = key(it);
    if (k == null) continue;
    if (m.has(k)) m.get(k).push(it); else m.set(k, [it]);
  }
  return [...m.values()].filter((g) => g.length > 1);
};

const COPY_NAME = /(\(\d+\)|[-_ ]copy( \(\d+\))?|- نسخة( \(\d+\))?|- Copie)$|^(copy of|نسخة من) /i;
const stem = (n) => n.replace(/\.[^.]+$/, '');

/** Puts the copy most likely to be the original first. */
function originalFirst(files) {
  const rank = (f) => [
    COPY_NAME.test(stem(f.name)) ? 1 : 0,
    /[\\/](downloads|التنزيلات|temp)[\\/]/i.test(f.p) ? 1 : 0,
    f.btime || f.mtime,
    f.p.length,
  ];
  return [...files].sort((a, b) => {
    const x = rank(a), y = rank(b);
    for (let i = 0; i < x.length; i++) if (x[i] !== y[i]) return x[i] - y[i];
    return a.p < b.p ? -1 : 1;
  });
}

/**
 * Files whose whole content is identical. Unknown file types are left out:
 * programs keep identical files on purpose, and deleting one breaks them.
 */
async function findDuplicates(entries, { onProgress = () => {}, cancelled = () => false } = {}) {
  const candidates = entries.filter((e) => e.cat !== 'folder' && e.cat !== 'other' && e.size > 0 && !e.cloud);
  const sameSize = groupBy(candidates, (e) => e.size).flat();

  // Two names for one file on the disk (hard links) free nothing when one goes.
  const ids = new Set();
  const distinct = [];
  let done = 0;
  for (const e of sameSize) {
    if (cancelled()) return null;
    try {
      const st = await fs.stat(e.p, { bigint: true });
      const id = `${st.dev}:${st.ino}`;
      if (st.ino !== 0n && ids.has(id)) continue;
      ids.add(id);
      distinct.push(e);
    } catch { /* gone since the scan */ }
  }

  const edges = new Map();
  for (const e of distinct) {
    if (cancelled()) return null;
    try { edges.set(e, `${e.size}:${await hashEdges(e.p, e.size)}`); } catch { /* locked or unreadable */ }
    onProgress({ stage: 'compare', done: ++done, total: distinct.length });
  }
  const likely = groupBy(distinct, (e) => edges.get(e));

  // The edges cover small files entirely; larger ones are read in full.
  const total = likely.reduce((s, g) => s + (g[0].size > 2 * EDGE ? g[0].size * g.length : 0), 0);
  let bytes = 0;
  const groups = [];
  for (const g of likely) {
    if (g[0].size <= 2 * EDGE) { groups.push(g); continue; }
    const full = new Map();
    for (const e of g) {
      try {
        const h = await hashAll(e.p, (n) => {
          bytes += n;
          onProgress({ stage: 'verify', done: bytes, total });
        }, cancelled);
        if (h) full.set(e, h);
      } catch { /* locked or unreadable */ }
      if (cancelled()) return null;
    }
    groups.push(...groupBy(g, (e) => full.get(e)));
  }
  return groups
    .map((g, i) => ({ id: i, size: g[0].size, cat: g[0].cat, files: originalFirst(g) }))
    .sort((a, b) => b.size * (b.files.length - 1) - a.size * (a.files.length - 1));
}

/**
 * The last check before anything is deleted: only files that were in the group,
 * unchanged since they were compared, and only while an unchanged copy remains.
 */
async function verifyDeletion(group, victims) {
  const unchanged = async (f) => {
    try {
      const st = await fs.stat(f.p);
      return st.size === f.size && st.mtimeMs === f.mtime;
    } catch { return false; }
  };
  const wanted = new Set(victims);
  const kept = group.files.filter((f) => !wanted.has(f.p));
  let safe = false;
  for (const f of kept) if (await unchanged(f)) { safe = true; break; }
  if (!safe) return [];
  const ok = [];
  for (const f of group.files) if (wanted.has(f.p) && await unchanged(f)) ok.push(path.resolve(f.p));
  return ok;
}

module.exports = { findDuplicates, verifyDeletion, originalFirst };
