'use strict';
// Pictures that look the same though their files differ: HEIC and JPG of one photo,
// a copy sent through WhatsApp, a resized version.
const SIDE = 32;

/** The brightness of a 32×32 miniature (BGRA) and the picture's shape. */
function features(bgra, ratio) {
  const n = SIDE * SIDE, gray = new Uint8Array(n);
  const mean = [0, 0, 0];
  for (let i = 0; i < n; i++) {
    const b = bgra[i * 4], g = bgra[i * 4 + 1], r = bgra[i * 4 + 2];
    gray[i] = 0.114 * b + 0.587 * g + 0.299 * r;
    mean[0] += r / n; mean[1] += g / n; mean[2] += b / n;
  }
  const bits = new Uint32Array(SIDE * SIDE / 32);
  for (let y = 0, k = 0; y < SIDE; y++) for (let x = 0; x < SIDE; x++, k++) {
    if (gray[k] > gray[y * SIDE + (x + 1) % SIDE] + 2) bits[k >> 5] |= 1 << (k & 31);
  }
  return { gray, bits, mean, ratio };
}
const ones = (v) => { v -= (v >>> 1) & 0x55555555; v = (v & 0x33333333) + ((v >>> 2) & 0x33333333); return (((v + (v >>> 4)) & 0x0f0f0f0f) * 0x01010101) >>> 24; };

function alike(a, b) {
  if (Math.abs(a.ratio / b.ratio - 1) > 0.02) return false;
  for (let i = 0; i < 3; i++) if (Math.abs(a.mean[i] - b.mean[i]) > 9) return false;
  let d = 0;
  for (let i = 0; i < a.bits.length; i++) if ((d += ones(a.bits[i] ^ b.bits[i])) > 150) return false;
  let sum = 0;
  for (let i = 0; i < a.gray.length; i++) sum += Math.abs(a.gray[i] - b.gray[i]);
  return sum / a.gray.length < 5;
}

const HEIC = /\.(heic|heif|hif)$/i;
/** Most pixels first; between equals the HEIC, which is the phone's original and the smaller file. */
function bestFirst(files) {
  return [...files].sort((a, b) => {
    const pa = a.w * a.h, pb = b.w * b.h;
    if (Math.abs(pa - pb) > 0.02 * Math.max(pa, pb)) return pb - pa;
    return (HEIC.test(b.name) - HEIC.test(a.name)) || b.size - a.size || a.p.length - b.p.length;
  });
}

/** Each picture is compared with the first of a group, so a chain of small changes can't join different pictures. */
function cluster(pictures) {
  const groups = [];
  for (const x of pictures) {
    const g = groups.find((y) => alike(y[0].features, x.features));
    if (g) g.push(x); else groups.push([x]);
  }
  return groups.filter((g) => g.length > 1).map((g) => {
    const files = bestFirst(g.map(({ entry }) => entry));
    return { size: files[0].size, cat: 'image', files };
  }).sort((a, b) => spare(b) - spare(a));
}
const spare = (g) => g.files.slice(1).reduce((s, f) => s + f.size, 0);

module.exports = { features, alike, cluster, bestFirst, SIDE };
