'use strict';
// Walking the disk and comparing files, away from the window so it never freezes.
const { parentPort } = require('worker_threads');
const { walk, listDir } = require('./scan');
const { findDuplicates } = require('./duplicates');
const { cluster } = require('./similar');
const { Usage } = require('./usage');
const { extractText, hasText, find } = require('./text');
const crypto = require('crypto');
const fs = require('fs/promises');
const path = require('path');

const cancelled = new Set();
let usage = null;

/** Text already taken out of a file is kept, so the next search is quick. */
async function textOf(e, cache) {
  const file = path.join(cache, crypto.createHash('sha1').update(`${e.p}|${e.mtime}|${e.size}`).digest('hex') + '.txt');
  try { return await fs.readFile(file, 'utf8'); } catch { /* not read yet */ }
  const text = await extractText(e.p);
  await fs.writeFile(file, text).catch(() => {});
  return text;
}
async function searchInside({ roots, query, cache }, send, progress, isCancelled) {
  const files = [];
  await walk(roots, { onBatch: (b) => files.push(...b.filter((e) => hasText(e.name) && !e.cloud)), cancelled: isCancelled });
  files.sort((a, b) => b.mtime - a.mtime);
  await fs.mkdir(cache, { recursive: true });
  let done = 0, unread = 0;
  for (const e of files) {
    if (isCancelled()) break;
    try {
      const hit = find(await textOf(e, cache), query);
      if (hit) send('hit', { ...e, hit });
    } catch { unread++; } // damaged, or locked with a password
    progress({ stage: 'read', done: ++done, total: files.length });
  }
  return { files: files.length, unread, stopped: isCancelled() };
}

parentPort.on('message', async ({ id, type, dir, roots, ...msg }) => {
  if (type === 'cancel') { cancelled.add(id); return; }
  const send = (event, data) => parentPort.postMessage({ id, event, data });
  const isCancelled = () => cancelled.has(id);
  let last = 0;
  const progress = (data) => {
    const now = Date.now();
    if (now - last > 100) { last = now; send('progress', data); }
  };
  try {
    if (type === 'list') send('done', await listDir(dir));
    if (type === 'walk') send('done', await walk(roots, { onBatch: (b) => send('batch', b), cancelled: isCancelled }));
    if (type === 'pictures') {
      const all = [];
      await walk(roots, { onBatch: (b) => { all.push(...b.filter((e) => e.cat === 'image' && !e.cloud)); progress({ stage: 'scan', done: all.length }); }, cancelled: isCancelled });
      send('done', all);
    }
    if (type === 'cluster') send('done', cluster(msg.pictures));
    if (type === 'search') send('done', await searchInside({ roots, ...msg }, send, progress, isCancelled));
    if (type === 'text') send('done', (await extractText(msg.p)).slice(0, 300_000));
    if (type === 'usage') {
      const u = new Usage(dir);
      const summary = await u.measure({ onProgress: progress, cancelled: isCancelled });
      if (summary) usage = u;
      send('done', summary);
    }
    if (type === 'usage-dir') send('done', await usage.children(dir));
    if (type === 'usage-removed') { usage?.remove(msg.p, msg.size); send('done', usage?.summary()); }
    if (type === 'dupes') {
      const all = [];
      await walk(roots, { onBatch: (b) => { all.push(...b); progress({ stage: 'scan', done: all.length }); }, cancelled: isCancelled });
      send('done', isCancelled() ? null : await findDuplicates(all, { onProgress: progress, cancelled: isCancelled }));
    }
  } catch (e) { send('error', e.code || String(e)); }
  cancelled.delete(id);
});
