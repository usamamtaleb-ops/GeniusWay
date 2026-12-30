'use strict';
// The parts of a HEIC file besides the picture that a JPG copy should keep:
// Exif (date taken, place, camera) and the colour profile.

function* boxes(b, from, to) {
  while (from + 8 <= to) {
    let size = b.readUInt32BE(from), head = 8;
    if (size === 1) { size = Number(b.readBigUInt64BE(from + 8)); head = 16; }
    if (size === 0) size = to - from;
    if (size < head || from + size > to) return;
    yield { type: b.toString('latin1', from + 4, from + 8), from: from + head, to: from + size };
    from += size;
  }
}
const child = (b, box, type, skip = 0) => { for (const c of boxes(b, box.from + skip, box.to)) if (c.type === type) return c; return null; };

function exifItem(b, meta) {
  const iinf = child(b, meta, 'iinf', 4), iloc = child(b, meta, 'iloc', 4);
  if (!iinf || !iloc) return null;
  let id = null;
  for (const e of boxes(b, iinf.from + (b[iinf.from] ? 8 : 6), iinf.to)) {
    const v = b[e.from];
    if (e.type !== 'infe' || v < 2) continue;
    const wide = v > 2;
    if (b.toString('latin1', e.from + (wide ? 10 : 8), e.from + (wide ? 14 : 12)) === 'Exif') id = wide ? b.readUInt32BE(e.from + 4) : b.readUInt16BE(e.from + 4);
  }
  if (id == null) return null;
  let o = iloc.from;
  const v = b[o];
  o += 4;
  const read = (n) => { const x = n === 8 ? Number(b.readBigUInt64BE(o)) : n ? b.readUIntBE(o, n) : 0; o += n; return x; };
  const s1 = read(1), s2 = read(1);
  const offsetSize = s1 >> 4, lengthSize = s1 & 15, baseSize = s2 >> 4, indexSize = v ? s2 & 15 : 0;
  for (let n = read(v < 2 ? 2 : 4); n > 0; n--) {
    const item = read(v < 2 ? 2 : 4), method = v ? read(2) & 15 : 0;
    read(2);
    const base = read(baseSize), extents = read(2);
    for (let i = 0; i < extents; i++) {
      read(indexSize);
      const at = base + read(offsetSize), length = read(lengthSize);
      if (item === id && method === 0 && extents === 1) return b.subarray(at, at + length);
    }
  }
  return null;
}

/** The TIFF block, with the rotation set to "upright": the decoded picture is already turned. */
function uprightTiff(item) {
  const t = Buffer.from(item.subarray(4 + item.readUInt32BE(0)));
  const le = t.toString('latin1', 0, 2) === 'II';
  if (!le && t.toString('latin1', 0, 2) !== 'MM') return null;
  const u16 = (o) => (le ? t.readUInt16LE(o) : t.readUInt16BE(o));
  const ifd = le ? t.readUInt32LE(4) : t.readUInt32BE(4);
  for (let i = 0, n = u16(ifd); i < n; i++) {
    const o = ifd + 2 + 12 * i;
    if (u16(o) === 0x0112) { if (le) t.writeUInt16LE(1, o + 8); else t.writeUInt16BE(1, o + 8); }
  }
  return t;
}

function readHeicMeta(b) {
  const out = { tiff: null, icc: null };
  try {
    const meta = child(b, { from: 0, to: b.length }, 'meta');
    if (!meta) return out;
    try { const e = exifItem(b, meta); if (e) out.tiff = uprightTiff(e); } catch { /* damaged Exif: the picture still opens */ }
    const iprp = child(b, meta, 'iprp', 4), ipco = iprp && child(b, iprp, 'ipco');
    if (ipco) for (const c of boxes(b, ipco.from, ipco.to)) {
      if (c.type === 'colr' && /^(prof|rICC)$/.test(b.toString('latin1', c.from, c.from + 4))) { out.icc = Buffer.from(b.subarray(c.from + 4, c.to)); break; }
    }
  } catch { /* not laid out as expected */ }
  return out;
}

/** Puts Exif and the colour profile at the start of a JPEG. */
function addToJpeg(jpeg, { tiff, icc }) {
  const segment = (marker, body) => {
    const head = Buffer.from([0xff, marker, 0, 0]);
    head.writeUInt16BE(body.length + 2, 2);
    return Buffer.concat([head, body]);
  };
  const parts = [jpeg.subarray(0, 2)];
  if (tiff && tiff.length < 65000) parts.push(segment(0xe1, Buffer.concat([Buffer.from('Exif\0\0', 'latin1'), tiff])));
  if (icc && icc.length < 65000) parts.push(segment(0xe2, Buffer.concat([Buffer.from('ICC_PROFILE\0\x01\x01', 'latin1'), icc])));
  return Buffer.concat([...parts, jpeg.subarray(2)]);
}
module.exports = { readHeicMeta, addToJpeg };
