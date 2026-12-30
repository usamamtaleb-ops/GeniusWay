'use strict';
// Walking the disk and comparing files, away from the window so it never freezes.
const { parentPort } = require('worker_threads');
const { walk, listDir } = require('./scan');
const { findDuplicates } = require('./duplicates');

const cancelled = new Set();
parentPort.on('message', async ({ id, type, dir, roots }) => {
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
    if (type === 'dupes') {
      const all = [];
      await walk(roots, { onBatch: (b) => { all.push(...b); progress({ stage: 'scan', done: all.length }); }, cancelled: isCancelled });
      send('done', isCancelled() ? null : await findDuplicates(all, { onProgress: progress, cancelled: isCancelled }));
    }
  } catch (e) { send('error', e.code || String(e)); }
  cancelled.delete(id);
});
