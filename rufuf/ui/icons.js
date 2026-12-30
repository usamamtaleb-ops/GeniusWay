// The folder-icon library: finding, suggesting and drawing.

/** One spelling for names that people write in several ways. */
export function normalise(s) {
  return ' ' + s.toLowerCase()
    .replace(/[\u064b-\u0652\u0640]/g, '')
    .replace(/[أإآ]/g, 'ا').replace(/ة/g, 'ه').replace(/ى/g, 'ي')
    .replace(/(\p{L})(\d)/gu, '$1 $2').replace(/(\d)(\p{L})/gu, '$1 $2')
    .replace(/[^\p{L}\p{N}+]+/gu, ' ').trim()
    .replace(/(^| )ال(?=\p{L}{3})/gu, '$1') + ' ';
}

/** The icon whose words appear in the folder's name; a brand beats a general symbol, then the longest match wins. */
export function suggest(name, icons) {
  const folder = normalise(name);
  let best = null, top = 0;
  for (const icon of icons) for (const w of [icon.name, ...icon.words]) {
    const n = normalise(w);
    const score = n.length + (icon.brand ? 100 : 0);
    if (n.length > 3 && score > top && folder.includes(n)) { best = icon; top = score; }
  }
  return best;
}

export function search(q, icons) {
  const n = normalise(q).trim();
  return n ? icons.filter((i) => [i.id, i.name, i.group, ...i.words].some((w) => normalise(w).includes(n))) : icons;
}

const rgb = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16));
const mix = (hex, to, t) => '#' + rgb(hex).map((c) => Math.round(c + (to - c) * t).toString(16).padStart(2, '0')).join('');
function luminance(hex) {
  const [r, g, b] = rgb(hex).map((c) => c / 255).map((c) => (c <= 0.04 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4));
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/** A folder in the given colour, with the symbol on its front. */
export function folderSvg(icon, color) {
  const ink = luminance(color) > 0.45 ? '#1b2529' : '#ffffff';
  const glyph = icon && `<svg x="72" y="96" width="112" height="112" viewBox="0 0 24 24" color="${ink}" ${icon.brand
    ? `fill="${ink}"` : `fill="none" stroke="${ink}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"`}>${icon.svg}</svg>`;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
<path d="M16 54a14 14 0 0 1 14-14h62a14 14 0 0 1 11 5l13 17h110a14 14 0 0 1 14 14v120H16z" fill="${mix(color, 0, 0.28)}"/>
<path d="M30 70h196v40H30z" fill="#fff" opacity=".92"/>
<path d="M12 92a12 12 0 0 1 12-12h208a12 12 0 0 1 12 12l-3 120a14 14 0 0 1-14 14H29a14 14 0 0 1-14-14z" fill="${color}"/>
<path d="M12 92a12 12 0 0 1 12-12h208a12 12 0 0 1 12 12v5a12 12 0 0 0-12-12H24a12 12 0 0 0-12 12z" fill="${mix(color, 255, 0.35)}"/>
${glyph || ''}</svg>`;
}
const urls = new Map();
export function folderUrl(icon, color) {
  const key = (icon?.id || '') + color;
  if (!urls.has(key)) urls.set(key, 'data:image/svg+xml,' + encodeURIComponent(folderSvg(icon, color)));
  return urls.get(key);
}

/** PNG pictures in the sizes Windows asks for. */
export async function pictures(icon, color) {
  const img = new Image();
  img.src = folderUrl(icon, color);
  await img.decode();
  return Promise.all([256, 64, 48, 32, 16].map(async (size) => {
    const c = Object.assign(document.createElement('canvas'), { width: size, height: size });
    const g = c.getContext('2d');
    g.imageSmoothingQuality = 'high';
    g.drawImage(img, 0, 0, size, size);
    const blob = await new Promise((r) => c.toBlob(r, 'image/png'));
    return { size, png: new Uint8Array(await blob.arrayBuffer()) };
  }));
}
