'use strict';
const { nativeImage, net } = require('electron');
const { Worker } = require('worker_threads');
const { pathToFileURL } = require('url');
const crypto = require('crypto');
const fs = require('fs/promises');
const os = require('os');
const path = require('path');
const { isHeic, isWebImage } = require('./categories');

const THUMB = 320;

/** A few decoders; the most recently asked-for picture goes first. */
class HeicPool {
  constructor() { this.max = Math.max(1, Math.min(3, os.cpus().length - 1)); this.idle = []; this.count = 0; this.queue = []; }
  decode(p, max) {
    return new Promise((resolve, reject) => { this.queue.push({ p, max, resolve, reject }); this.next(); });
  }
  next() {
    if (!this.queue.length) return;
    if (!this.idle.length && this.count < this.max) {
      this.count++;
      this.idle.push(new Worker(path.join(__dirname, 'heic-worker.js')));
    }
    const w = this.idle.pop();
    if (!w) return;
    const job = this.queue.pop();
    const finish = (fn, v, alive) => {
      w.off('message', onMessage); // not removeAllListeners: Node keeps its own there
      w.off('error', onError);
      if (alive) this.idle.push(w); else this.count--;
      fn(v);
      this.next();
    };
    const onMessage = (m) => (m.error ? finish(job.reject, new Error(m.error), true) : finish(job.resolve, m, true));
    const onError = (e) => finish(job.reject, e, false);
    w.on('message', onMessage);
    w.on('error', onError);
    w.postMessage({ p: job.p, max: job.max });
  }
}

class Pictures {
  constructor(cacheDir) { this.cacheDir = cacheDir; this.pool = new HeicPool(); this.full = new Map(); }

  async heic(p, max) {
    const { data, width, height } = await this.pool.decode(p, max);
    const img = nativeImage.createFromBitmap(Buffer.from(data.buffer, data.byteOffset, data.byteLength), { width, height });
    return img.toJPEG(max ? 82 : 93);
  }

  async thumb(p) {
    const st = await fs.stat(p);
    const key = crypto.createHash('sha1').update(`${p}|${st.mtimeMs}|${st.size}`).digest('hex');
    const cached = path.join(this.cacheDir, key + '.jpg');
    try { return await fs.readFile(cached); } catch { /* not made yet */ }
    const jpeg = isHeic(p)
      ? await this.heic(p, THUMB)
      : (await nativeImage.createThumbnailFromPath(p, { width: THUMB, height: THUMB })).toJPEG(82);
    await fs.mkdir(this.cacheDir, { recursive: true });
    await fs.writeFile(cached, jpeg).catch(() => {});
    return jpeg;
  }

  async whole(p) {
    const key = `${p}|${(await fs.stat(p)).mtimeMs}`;
    if (!this.full.has(key)) {
      const work = this.heic(p, 0);
      this.full.set(key, work);
      work.catch(() => this.full.delete(key));
      if (this.full.size > 5) this.full.delete(this.full.keys().next().value);
    }
    return this.full.get(key);
  }

  /** picture://thumb/?p=… and picture://full/?p=… */
  async respond(request) {
    const url = new URL(request.url);
    const p = url.searchParams.get('p');
    const jpeg = (b) => new Response(b, { headers: { 'content-type': 'image/jpeg' } });
    const original = () => net.fetch(pathToFileURL(p).href);
    try {
      if (url.hostname === 'full') return isHeic(p) ? jpeg(await this.whole(p)) : isWebImage(p) ? await original() : jpeg(await this.thumb(p));
      try { return jpeg(await this.thumb(p)); } catch (e) {
        if (isWebImage(p)) return await original();
        throw e;
      }
    } catch { return new Response(null, { status: 404 }); }
  }
}
module.exports = { Pictures };
