'use strict';
const { nativeImage, net } = require('electron');
const { Worker } = require('worker_threads');
const { pathToFileURL } = require('url');
const crypto = require('crypto');
const fs = require('fs/promises');
const os = require('os');
const path = require('path');
const { Readable } = require('stream');
const { createReadStream } = require('fs');
const { isHeic, isWebImage } = require('./categories');
const { readHeicMeta, addToJpeg } = require('./heicmeta');
const { features, SIDE } = require('./similar');
const { freeName } = require('./files');
const { imageSizeFromFile } = require('image-size/fromFile');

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
    if (max) return img.toJPEG(82);
    return addToJpeg(img.toJPEG(93), readHeicMeta(await fs.readFile(p)));
  }

  async systemThumb(p) {
    try { return await nativeImage.createThumbnailFromPath(p, { width: THUMB, height: THUMB }); } catch (e) {
      const img = /\.(jpe?g|jfif|png)$/i.test(p) ? nativeImage.createFromPath(p) : null;
      if (!img || img.isEmpty()) throw e;
      const { width, height } = img.getSize();
      return width > height ? img.resize({ width: THUMB }) : img.resize({ height: THUMB });
    }
  }

  /** What is needed to tell whether two pictures look the same. */
  async features(p) {
    const img = nativeImage.createFromBuffer(await this.thumb(p));
    const { width, height } = img.getSize();
    const small = img.resize({ width: SIDE, height: SIDE, quality: 'best' });
    const { width: w = 0, height: h = 0 } = await imageSizeFromFile(p).catch(() => ({}));
    return { w, h, features: features(small.toBitmap({ scaleFactor: 1 }), width / height) };
  }

  /** Saves a JPG beside the HEIC, with its date and place. The HEIC is left as it is. */
  async toJpg(p) {
    const target = await freeName(p.replace(/\.[^.]+$/, '') + '.jpg');
    await fs.writeFile(target, await this.heic(p, 0), { flag: 'wx' });
    const st = await fs.stat(p);
    await fs.utimes(target, st.atime, st.mtime);
    return target;
  }

  /** A video or a sound, in the pieces the player asks for. */
  async media(p, request) {
    const { size } = await fs.stat(p);
    const m = /^bytes=(\d*)-(\d*)$/.exec(request.headers.get('range') || '');
    const from = m ? (m[1] ? +m[1] : Math.max(0, size - +m[2])) : 0;
    const to = m && m[1] && m[2] ? Math.min(+m[2], size - 1) : size - 1;
    if (from > to) return new Response(null, { status: 416, headers: { 'content-range': `bytes */${size}` } });
    const headers = { 'accept-ranges': 'bytes', 'content-length': String(to - from + 1) };
    if (m) headers['content-range'] = `bytes ${from}-${to}/${size}`;
    return new Response(Readable.toWeb(createReadStream(p, { start: from, end: to })), { status: m ? 206 : 200, headers });
  }

  async thumb(p) {
    const st = await fs.stat(p);
    const key = crypto.createHash('sha1').update(`${p}|${st.mtimeMs}|${st.size}`).digest('hex');
    const cached = path.join(this.cacheDir, key + '.jpg');
    try { return await fs.readFile(cached); } catch { /* not made yet */ }
    const jpeg = isHeic(p)
      ? await this.heic(p, THUMB)
      : (await this.systemThumb(p)).toJPEG(82);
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
      if (url.hostname === 'media') return await this.media(p, request);
      if (url.hostname === 'full') return isHeic(p) ? jpeg(await this.whole(p)) : isWebImage(p) ? await original() : jpeg(await this.thumb(p));
      try { return jpeg(await this.thumb(p)); } catch (e) {
        if (isWebImage(p)) return await original();
        throw e;
      }
    } catch { return new Response(null, { status: 404 }); }
  }
}
module.exports = { Pictures };
