'use strict';
// The words inside documents, for searching and for previews.
const fs = require('fs/promises');
const path = require('path');
const { pathToFileURL } = require('url');
const { unzip, strFromU8 } = require('fflate');
const { extOf } = require('./categories');

const PLAIN = new Set(['txt', 'md', 'csv']);
const ZIPPED = { // which parts of the package hold the text, and where a line ends
  docx: { part: /^word\/(document|header\d*|footer\d*|footnotes)\.xml$/, line: /<\/w:p>|<w:br\b[^>]*>/g, gap: /<w:tab\/>|<\/w:tc>/g },
  docm: 'docx', dotx: 'docx',
  xlsx: { part: /^xl\/(sharedStrings|worksheets\/sheet\d+)\.xml$/, line: /<\/si>|<\/row>/g, gap: /<\/c>/g },
  xlsm: 'xlsx',
  pptx: { part: /^ppt\/slides\/slide\d+\.xml$/, line: /<\/a:p>/g, gap: /<a:tab\/>/g },
  ppsx: 'pptx', pptm: 'pptx',
  odt: { part: /^content\.xml$/, line: /<\/text:(p|h)>/g, gap: /<text:tab\/>|<\/table:table-cell>/g },
  ods: 'odt', odp: 'odt',
};
const MAX = 60 * 1024 * 1024;
const hasText = (name) => { const e = extOf(name); return PLAIN.has(e) || e in ZIPPED || e === 'pdf'; };

const entity = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'" };
const unescape = (s) => s.replace(/&(#x[0-9a-f]+|#\d+|\w+);/gi, (m, e) => {
  if (e[0] !== '#') return entity[e] ?? m;
  const n = /^#x/i.test(e) ? parseInt(e.slice(2), 16) : +e.slice(1);
  return n > 0 && n <= 0x10ffff ? String.fromCodePoint(n) : '';
});

function decodePlain(buf) {
  if (buf[0] === 0xff && buf[1] === 0xfe) return buf.toString('utf16le', 2);
  try { return new TextDecoder('utf-8', { fatal: true }).decode(buf); } catch { return new TextDecoder('windows-1256').decode(buf); }
}

/** Shared strings are listed apart from the sheets, so the cells' numbers are matched back to them. */
function sheetText(parts) {
  const cell = (x) => unescape([...x.matchAll(/<t\b[^>]*>([^<]*)<\/t>/g)].map((m) => m[1]).join(''));
  const shared = [...(parts['xl/sharedStrings.xml'] || '').matchAll(/<si>([\s\S]*?)<\/si>/g)].map((m) => cell(m[1]));
  const sheets = Object.keys(parts).filter((k) => k.includes('/sheet')).sort(new Intl.Collator('en', { numeric: true }).compare);
  return sheets.map((k) => [...parts[k].matchAll(/<row\b[^>]*>([\s\S]*?)<\/row>/g)].map((r) => [...r[1].matchAll(/<c\b([^>]*)>([\s\S]*?)<\/c>/g)].map(([, attrs, body]) => {
    const v = /<v>([^<]*)<\/v>/.exec(body)?.[1];
    return /t="s"/.test(attrs) ? shared[v] ?? '' : v != null ? unescape(v) : cell(body);
  }).join('\t')).join('\n')).join('\n\n');
}

async function zipped(buf, kind) {
  const files = await new Promise((resolve, reject) => {
    unzip(buf, { filter: (f) => kind.part.test(f.name) && f.originalSize < MAX }, (e, r) => (e ? reject(e) : resolve(r)));
  });
  const parts = Object.fromEntries(Object.entries(files).map(([k, v]) => [k, strFromU8(v)]));
  if (kind === ZIPPED.xlsx) return sheetText(parts);
  return Object.keys(parts).sort(new Intl.Collator('en', { numeric: true }).compare)
    .map((k) => unescape(parts[k].replace(kind.line, '\n').replace(kind.gap, '\t').replace(/<[^>]*>/g, ''))).join('\n');
}

let pdfjs;
async function pdfText(buf) {
  if (!pdfjs) {
    // Only needed for drawing pages, which is not done here, but looked for on loading.
    for (const n of ['DOMMatrix', 'Path2D', 'ImageData']) globalThis[n] ||= class {};
    const dir = path.join(path.dirname(require.resolve('pdfjs-dist/package.json')), 'legacy', 'build').replace(/app\.asar(?=[\\/])/, 'app.asar.unpacked');
    pdfjs = await import(pathToFileURL(path.join(dir, 'pdf.mjs')).href);
    pdfjs.GlobalWorkerOptions.workerSrc = pathToFileURL(path.join(dir, 'pdf.worker.mjs')).href;
  }
  const task = pdfjs.getDocument({ data: new Uint8Array(buf), isEvalSupported: false, disableFontFace: true, verbosity: 0 });
  try {
    const doc = await task.promise;
    const pages = [];
    for (let i = 1; i <= doc.numPages; i++) {
      const page = await doc.getPage(i);
      pages.push((await page.getTextContent()).items.map((t) => (t.str ?? '') + (t.hasEOL ? '\n' : '')).join(''));
      page.cleanup();
    }
    return pages.join('\n');
  } finally { await task.destroy(); }
}

async function extractText(p) {
  if ((await fs.stat(p)).size > MAX) return '';
  const buf = await fs.readFile(p), ext = extOf(p);
  if (ext === 'pdf') return (await pdfText(buf)).normalize('NFKC'); // PDFs may store Arabic as drawn shapes
  if (PLAIN.has(ext)) return decodePlain(buf);
  const kind = ZIPPED[ext];
  return kind ? zipped(buf, typeof kind === 'string' ? ZIPPED[kind] : kind) : '';
}

/** One spelling for the ways a word is written, with the place each letter came from. */
function fold(s) {
  let out = '';
  const at = [];
  for (let i = 0; i < s.length; i++) {
    let c = s[i];
    if (/[\u064b-\u0652\u0640\u200c-\u200f\u202a-\u202e\u2066-\u2069]/.test(c)) continue;
    if ('أإآٱ'.includes(c)) c = 'ا'; else if (c === 'ة') c = 'ه'; else if (c === 'ى') c = 'ي';
    else if (/\s/.test(c)) { if (out.endsWith(' ')) continue; c = ' '; }
    for (const x of c.toLowerCase()) { out += x; at.push(i); }
  }
  return { out, at };
}
function find(text, query) {
  const q = fold(query).out.trim();
  if (!q) return null;
  const { out, at } = fold(text);
  const i = out.indexOf(q);
  if (i < 0) return null;
  const from = at[i], to = at[i + q.length - 1] + 1;
  const flat = (s) => s.replace(/\s+/g, ' ');
  return { before: flat(text.slice(Math.max(0, from - 60), from)), hit: flat(text.slice(from, to)), after: flat(text.slice(to, to + 90)) };
}

module.exports = { extractText, hasText, find };
