'use strict';
const { parentPort } = require('worker_threads');
const fs = require('fs/promises');
const decode = require('heic-decode');

/** RGBA to BGRA, averaging blocks of pixels when the picture is larger than `max`. */
function toBgra({ data, width, height }, max) {
  const step = max ? Math.max(1, Math.floor(Math.max(width, height) / max)) : 1;
  const w = Math.floor(width / step), h = Math.floor(height / step);
  const out = Buffer.allocUnsafeSlow(w * h * 4);
  const n = step * step;
  for (let y = 0, o = 0; y < h; y++) {
    for (let x = 0; x < w; x++, o += 4) {
      let r = 0, g = 0, b = 0;
      for (let j = 0; j < step; j++) {
        let i = ((y * step + j) * width + x * step) * 4;
        for (let k = 0; k < step; k++, i += 4) { r += data[i]; g += data[i + 1]; b += data[i + 2]; }
      }
      out[o] = b / n; out[o + 1] = g / n; out[o + 2] = r / n; out[o + 3] = 255;
    }
  }
  return { width: w, height: h, data: out };
}

parentPort.on('message', async ({ p, max }) => {
  try {
    const img = toBgra(await decode({ buffer: await fs.readFile(p) }), max);
    parentPort.postMessage(img, [img.data.buffer]);
  } catch (e) { parentPort.postMessage({ error: String(e) }); }
});
