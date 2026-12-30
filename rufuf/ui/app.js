import { suggest, search, folderUrl, pictures } from './icons.js';

const api = window.rufuf;
const $ = (id) => document.getElementById(id);
const CATS = [
  ['folder', 'المجلدات'], ['image', 'الصور'], ['word', 'وورد ونصوص'], ['pdf', 'PDF'], ['excel', 'إكسل'],
  ['slides', 'عروض'], ['video', 'فيديو'], ['audio', 'صوتيات'], ['archive', 'ملفات مضغوطة'], ['other', 'ملفات أخرى'],
];
const catName = Object.fromEntries(CATS);
const FOLDER = '#d9a21b';

/* ---------- small helpers ---------- */
function h(tag, props = {}, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (v == null || v === false) continue;
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (k === 'style') el.style.cssText = v;
    else el.setAttribute(k, v === true ? '' : v);
  }
  el.append(...kids.flat().filter((k) => k != null && k !== false));
  return el;
}
const ICON = {
  right: 'M9 18l6-6-6-6', left: 'M15 18l-6-6 6-6', reload: 'M21 12a9 9 0 1 1-3-6.7L21 8M21 3v5h-5',
  close: 'M18 6 6 18M6 6l12 12',
};
function svg(name) {
  const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('class', 'i'); s.setAttribute('aria-hidden', 'true');
  const p = document.createElementNS('http://www.w3.org/2000/svg', 'path');
  p.setAttribute('d', ICON[name]); s.append(p);
  return s;
}
const num = (n) => n.toLocaleString('en');
const plural = new Intl.PluralRules('ar');
function count(n, [one, two, few, many]) {
  if (n === 1) return one;
  if (n === 2) return two;
  const r = plural.select(n);
  return `${num(n)} ${r === 'few' || n === 0 ? few : r === 'many' ? many : one.split(' ')[0]}`;
}
// The dual is in the form that follows a verb or another noun, so every sentence is built that way.
const FILES = ['ملف واحد', 'ملفين', 'ملفات', 'ملفًا'];
const ITEMS = ['عنصر واحد', 'عنصرين', 'عناصر', 'عنصرًا'];
const PHOTOS = ['صورة واحدة', 'صورتين', 'صور', 'صورة'];
const COPIES = ['نسخة واحدة', 'نسختين', 'نسخ', 'نسخة'];
const FOLDERS = ['مجلد واحد', 'مجلدين', 'مجلدات', 'مجلدًا'];
function bytes(n) {
  const u = ['B', 'KB', 'MB', 'GB', 'TB'];
  let i = 0;
  while (n >= 1024 && i < 4) { n /= 1024; i++; }
  return `\u2066${n >= 100 || i === 0 ? Math.round(n) : n.toFixed(1)} ${u[i]}\u2069`;
}
const pic = (kind, p) => `picture://${kind}/?p=${encodeURIComponent(p)}`;
const ext = (n) => { const i = n.lastIndexOf('.'); return i > 0 ? n.slice(i + 1).toUpperCase().slice(0, 5) : ''; };
let sep = '\\';
const base = (p) => p.replace(/[\\/]+$/, '').split(/[\\/]/).pop() || p;
const parent = (p) => {
  const cut = p.replace(/[\\/]+$/, '').lastIndexOf(sep);
  if (cut < 0) return p;
  const up = p.slice(0, cut);
  return /^[a-z]:$/i.test(up) || !up ? up + sep : up;
};
let toastTimer;
function toast(text) {
  $('toast').textContent = text;
  $('toast').classList.add('on');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => $('toast').classList.remove('on'), 4500);
}
function openDialog(big, ...kids) {
  const d = $('dialog');
  d.className = big ? 'big' : '';
  d.replaceChildren(...kids);
  d.showModal();
  return d;
}
function confirmBox(title, text, yes) {
  return new Promise((resolve) => {
    const d = openDialog(false, h('h2', {}, title), h('p', {}, text), h('div', { class: 'row' },
      h('button', { class: 'main', onclick: () => { d.returnValue = 'yes'; d.close('yes'); } }, yes),
      h('button', { onclick: () => d.close('no') }, 'إلغاء')));
    d.returnValue = 'no';
    d.addEventListener('close', () => resolve(d.returnValue === 'yes'), { once: true });
  });
}

/* ---------- state ---------- */
let icons = [], home = [], drives = [];
let library = [];          // every file under the home folders
let walking = null;        // id of the running walk
let libraryId = null;      // the walk that fills `library`; its last files may arrive after it ends
let entries = [];          // what the current view lists
let error = null;
let view = { kind: 'home' };
const past = [], future = [];
let shown = [];            // files in the order they appear on screen
let selected = new Set();  // paths
let anchor = 0;
let ids = 0;
const newHunt = () => ({ state: 'idle', roots: null, groups: [], going: new Map(), cat: null });
const hunts = { dupes: newHunt(), similar: newHunt() }; // same files, and pictures that look the same
const usage = { state: 'idle' };
const finding = { state: 'idle', hits: [] };
// Pages that are not shelves, and how each is drawn.
const PAGES = { dupes: () => drawHunt(), similar: () => drawHunt(), usage: () => drawUsage(), find: () => drawFind() };
const iconById = (id) => icons.find((i) => i.id === id);

/* ---------- navigation ---------- */
const same = (a, b) => a.kind === b.kind && a.dir === b.dir && a.cat === b.cat && a.q === b.q;
function go(next, { replace } = {}) {
  if (!replace && !same(next, view)) { past.push({ ...view, scroll: $('view').scrollTop }); future.length = 0; }
  show(next);
}
function step(from, to) {
  if (!from.length) return;
  to.push({ ...view, scroll: $('view').scrollTop });
  show(from.pop());
}
let deep = localStorage.getItem('deep') !== 'no'; // a folder shows what its inner folders hold too
let inside = null; // { id, top } of the walk that fills the open folder
async function readInside(at) {
  const id = `i${++ids}`;
  inside = { id, top: new Set(entries.map((e) => e.p)), busy: true };
  drawWhere();
  await api.walk(id, [at.dir]);
  if (inside?.id !== id) return;
  inside.busy = false;
  draw();
}
async function show(next) {
  if (inside) { api.cancel(inside.id); inside = null; }
  view = next;
  selected.clear();
  error = null;
  $('search').value = '';
  if (view.kind === 'dir') {
    entries = [];
    draw();
    const r = await api.list(`l${++ids}`, view.dir);
    if (view !== next) return; // already elsewhere
    if (r.error) error = r.error; else { entries = r.data; if (deep) readInside(next); }
  } else entries = library;
  draw();
  $('view').scrollTop = next.scroll || 0;
}
async function readHome() {
  if (walking) api.cancel(walking);
  const id = walking = libraryId = `w${++ids}`;
  library = [];
  if (view.kind !== 'dir') entries = library;
  draw();
  await api.walk(id);
  if (walking !== id) return;
  walking = null;
  draw();
}
let drawSoon;
api.onBatch((id, batch) => {
  if (id === inside?.id) {
    // The folder's own files are listed already.
    for (const e of batch) if (!inside.top.has(e.p)) entries.push(e);
    drawSoon ||= setTimeout(() => { drawSoon = null; draw(); }, 600);
    return;
  }
  if (id !== libraryId) return;
  for (const e of batch) library.push(e);
  drawSoon ||= setTimeout(() => { drawSoon = null; if (!(view.kind in PAGES) && view.kind !== 'dir') draw(); else drawNav(); }, 600);
});

/* ---------- side panel ---------- */
function drawNav() {
  const n = {};
  for (const e of library) n[e.cat] = (n[e.cat] || 0) + 1;
  const btn = (label, target, { color, count: c, title } = {}) => h('button', {
    'aria-current': same(target, view) ? 'page' : null, title, onclick: () => go(target),
  }, color && h('span', { class: 'tab', style: `background:var(--${color})` }), h('span', { class: 'label' }, h('bdi', {}, label)), c && h('span', { class: 'n' }, num(c)));
  const at = $('nav').scrollTop;
  $('nav').replaceChildren(
    btn('البيت', { kind: 'home' }),
    h('h2', {}, 'توفير المساحة'),
    btn('الملفات المكررة', { kind: 'dupes' }),
    btn('الصور المتشابهة', { kind: 'similar' }),
    btn('ما يملأ القرص', { kind: 'usage' }),
    h('h2', {}, 'حسب النوع'),
    ...CATS.filter(([id]) => n[id]).map(([id, name]) => btn(name, { kind: 'cat', cat: id }, { color: id, count: n[id] })),
    h('h2', {}, 'الأماكن'),
    ...home.map((d) => btn(PLACES[base(d).toLowerCase()] || base(d), { kind: 'dir', dir: d }, { title: d })),
    ...drives.map((d) => btn(d === '/' ? 'النظام' : `القرص ${d[0]}`, { kind: 'dir', dir: d })),
    h('button', { onclick: editHome }, 'مجلدات البيت…'),
    h('button', { onclick: tidyDialog }, 'ترتيب التنزيلات…'));
  $('nav').scrollTop = at;
}
const PLACES = { desktop: 'سطح المكتب', documents: 'المستندات', downloads: 'التنزيلات', pictures: 'مجلد الصور', videos: 'مجلد الفيديو', music: 'مجلد الموسيقى' };

function editHome() {
  const d = openDialog(false);
  const change = (dirs) => { home = dirs; api.setHome(home); readHome(); fill(); };
  const fill = () => d.replaceChildren(
    h('h2', {}, 'مجلدات البيت'),
    h('p', {}, 'يجمع البيت ملفات هذه المجلدات وكل ما بداخلها. إزالة مجلد من هنا لا تحذف منه شيئًا.'),
    ...home.map((p) => h('div', { class: 'copy' }, h('span', { class: 'path' }, p),
      h('button', { onclick: () => change(home.filter((x) => x !== p)) }, 'إزالة'))),
    h('div', { class: 'row' },
      h('button', { class: 'main', onclick: async () => { const p = await api.pickFolder(); if (p && !home.includes(p)) change([...home, p]); } }, 'إضافة مجلد'),
      h('button', { onclick: () => d.close() }, 'تم')));
  fill();
}

/* ---------- the shelves ---------- */
const sorters = {
  new: (a, b) => b.mtime - a.mtime, old: (a, b) => a.mtime - b.mtime, big: (a, b) => b.size - a.size,
  name: new Intl.Collator('ar', { numeric: true }).compare,
};
function sorted(list) {
  const s = $('sort').value;
  return [...list].sort(s === 'name' ? (a, b) => sorters.name(a.name, b.name) : sorters[s]);
}
let rows = [], columns = 1;
const HEAD = 52, SHELF = 206;

function layout() {
  const q = $('search').value.trim().toLowerCase();
  const list = q ? entries.filter((e) => e.name.toLowerCase().includes(q)) : entries;
  columns = Math.max(2, Math.floor(($('view').clientWidth - 48) / 138));
  const by = {};
  for (const e of list) (by[e.cat] ||= []).push(e);
  rows = []; shown = [];
  let y = 0;
  for (const [cat] of CATS) {
    if (view.kind === 'cat' && cat !== view.cat) continue;
    if (!by[cat]) continue;
    let files = sorted(by[cat]);
    const total = files.length;
    const brief = view.kind === 'home' && !q;
    if (brief) files = files.slice(0, columns);
    rows.push({ y, head: true, cat, total, brief: brief && total > files.length });
    y += HEAD;
    for (let i = 0; i < files.length; i += columns) {
      rows.push({ y, cat, from: shown.length, files: files.slice(i, i + columns) });
      shown.push(...files.slice(i, i + columns));
      y += SHELF;
    }
    y += 6;
  }
  return y;
}
function sheet(e) { return h('div', { class: `sheet${e.cat === 'slides' || e.cat === 'video' ? ' wide' : ''}`, style: `--c:var(--${e.cat})` }, ext(e.name)); }
function face(e) {
  if (e.cat === 'folder') {
    const i = e.icon && iconById(e.icon.id);
    return h('img', { class: 'folder', alt: '', draggable: 'false', src: folderUrl(i, e.icon?.color || FOLDER) });
  }
  if ((e.cat !== 'image' && e.cat !== 'video') || e.cloud) return sheet(e);
  return h('img', { alt: '', draggable: 'false', src: pic('thumb', e.p), onerror: (ev) => ev.target.replaceWith(sheet(e)) });
}
function rowEl(r) {
  if (r.head) {
    return h('div', { class: 'shelf-head', style: `top:${r.y}px` }, h('h3', {}, catName[r.cat]),
      h('span', { class: 'n' }, num(r.total)),
      r.cat === 'folder' && h('button', { onclick: suggestDialog }, 'اقترح أيقونات للمجلدات'),
      r.brief && h('button', { onclick: () => go({ kind: 'cat', cat: r.cat }) }, 'عرض الكل'));
  }
  return h('div', { class: 'shelf', role: 'row', style: `top:${r.y}px;--c:var(--${r.cat});grid-template-columns:repeat(${columns},1fr)` },
    r.files.map((e, i) => h('div', {
      class: 'item', role: 'option', tabindex: r.from + i === anchor ? 0 : -1, 'data-i': r.from + i,
      'aria-selected': String(selected.has(e.p)), title: `${e.p}\n${e.cat === 'folder' ? '' : bytes(e.size) + (e.cloud ? ' (على OneDrive فقط)' : '')}`,
    }, h('div', { class: 'stand' }, face(e)), h('div', { class: 'name' }, h('bdi', {}, e.name)))));
}
const live = new Map(); // row key -> its element
/** Equal keys mean equal rows, so a redraw while the disk is being read leaves them alone. */
const rowKey = (r) => (r.head ? `${r.y}|${r.cat}|${r.total}|${r.brief}`
  : [r.y, r.from, columns, ...r.files.map((e) => `${e.p}|${e.mtime}|${e.icon ? e.icon.id + e.icon.color : ''}`)].join('\n'));
/** Only the rows near the screen exist, so a hundred thousand files scroll smoothly. */
function paint() {
  const v = $('view'), from = v.scrollTop - 500, to = v.scrollTop + v.clientHeight + 500;
  const wanted = new Map(rows.filter((r) => r.y + SHELF > from && r.y < to).map((r) => [r.key ||= rowKey(r), r]));
  for (const [k, el] of live) if (!wanted.has(k)) { el.remove(); live.delete(k); }
  const canvas = v.firstElementChild;
  for (const [k, r] of wanted) if (!live.has(k)) { const el = rowEl(r); live.set(k, el); canvas.append(el); }
}
function draw() {
  drawNav();
  drawWhere();
  drawSelection();
  $('back').disabled = !past.length;
  $('forward').disabled = !future.length;
  $('search').hidden = $('sort').hidden = view.kind in PAGES;
  $('deep').hidden = view.kind in PAGES || !$('search').value.trim();
  if (view.kind in PAGES) { rows = []; shown = []; live.clear(); PAGES[view.kind](); return; }
  const v = $('view'), at = v.scrollTop, focused = document.activeElement?.dataset?.i;
  const height = layout();
  anchor = Math.min(anchor, Math.max(0, shown.length - 1));
  if (!rows.length) { live.clear(); v.replaceChildren(emptyNote()); return; }
  if (v.firstElementChild?.getAttribute('role') !== 'listbox') {
    live.clear();
    v.replaceChildren(h('div', { role: 'listbox', 'aria-multiselectable': 'true', 'aria-label': 'الملفات', style: 'position:relative' }));
  }
  v.firstElementChild.style.height = `${height + 20}px`;
  v.scrollTop = at;
  paint();
  markSelection();
  if (focused != null && document.activeElement?.dataset?.i == null) focusItem(anchor);
}
function emptyNote() {
  const note = (t, p, ...b) => h('div', { class: 'note' }, h('h3', {}, t), p && h('p', {}, p), h('div', { class: 'row' }, b));
  if (error) {
    return note('تعذّر فتح هذا المجلد', error === 'ENOENT' ? 'المجلد غير موجود. ربما نُقل أو حُذف أو فُصل القرص.' : error === 'EPERM' || error === 'EACCES' ? 'ويندوز لا يسمح لحسابك بقراءته.' : `رمز الخطأ: ${error}`);
  }
  if ($('search').value.trim()) return note('لا يوجد اسم مطابق', 'جرّب كلمة أقصر، أو ابحث عن الكلمة داخل الملفات نفسها.', h('button', { class: 'main', onclick: searchInside }, 'ابحث داخل الملفات'));
  if (view.kind === 'dir') return note('هذا المجلد فارغ');
  if (walking) return note('أقرأ ملفاتك…');
  return note('لا توجد ملفات في البيت', 'أضف المجلدات التي تحفظ فيها ملفاتك.', h('button', { class: 'main', onclick: editHome }, 'إضافة مجلد'));
}
function drawWhere() {
  const w = $('where');
  if (view.kind !== 'dir') { w.replaceChildren({ home: 'البيت', dupes: 'الملفات المكررة', similar: 'الصور المتشابهة', usage: 'ما يملأ القرص', find: `«${view.q}» داخل الملفات`, cat: catName[view.cat] }[view.kind]); return; }
  const parts = [];
  for (let d = view.dir; ; d = parent(d)) { parts.unshift(d); if (parent(d) === d || parent(d).length >= d.length) break; }
  w.replaceChildren(...parts.flatMap((d, i) => [i ? h('span', { class: 'sep' }, '‹') : null,
    h('button', { title: d, onclick: () => go({ kind: 'dir', dir: d }) }, h('bdi', {}, base(d)))]).filter(Boolean),
  h('label', { class: 'deep', title: 'يعرض ملفات كل المجلدات التي بداخله مهما كان عمقها' },
    h('input', { type: 'checkbox', checked: deep, onchange: (ev) => { deep = ev.target.checked; localStorage.setItem('deep', deep ? 'yes' : 'no'); reload(); } }),
    inside?.busy ? 'أقرأ ما بداخله…' : 'مع ما بداخل مجلداته'));
}

/* ---------- selecting and acting ---------- */
const chosen = () => shown.filter((e) => selected.has(e.p));
function markSelection() {
  for (const el of $('view').querySelectorAll('.item')) el.setAttribute('aria-selected', String(selected.has(shown[el.dataset.i]?.p)));
  drawSelection();
}
function focusItem(i) {
  const row = rows.find((r) => !r.head && i >= r.from && i < r.from + r.files.length);
  if (!row) return;
  const v = $('view');
  if (row.y < v.scrollTop) v.scrollTop = row.y - 10;
  if (row.y + SHELF > v.scrollTop + v.clientHeight) v.scrollTop = row.y + SHELF - v.clientHeight;
  anchor = i;
  paint();
  for (const el of v.querySelectorAll('.item')) el.tabIndex = +el.dataset.i === i ? 0 : -1;
  v.querySelector(`[data-i="${i}"]`)?.focus({ preventScroll: true });
}
function pick(i, { ctrl, shift } = {}) {
  const e = shown[i];
  if (!e) return;
  if (shift) {
    if (!ctrl) selected.clear();
    for (let k = Math.min(anchor, i); k <= Math.max(anchor, i); k++) selected.add(shown[k].p);
    const keep = anchor; focusItem(i); anchor = keep;
  } else {
    if (ctrl) { if (!selected.delete(e.p)) selected.add(e.p); } else { selected.clear(); selected.add(e.p); }
    focusItem(i);
  }
  markSelection();
}
async function openEntry(e) {
  if (e.cat === 'folder') { go({ kind: 'dir', dir: e.p }); return; }
  if (e.cat === 'image' && !/\.(psd|raw|cr2|cr3|nef|arw|dng)$/i.test(e.name)) {
    const list = shown.filter((x) => x.cat === 'image');
    openViewer(list.includes(e) ? list : [e], e);
    return;
  }
  openOutside(e);
}
async function openOutside(e) {
  const problem = await api.open(e.p);
  if (problem) toast(`لم يُفتح الملف. قد لا يوجد على الجهاز برنامج يفتح ${ext(e.name)}.`);
}
function forget(paths) {
  const gone = new Set(paths);
  library = library.filter((e) => !gone.has(e.p));
  entries = view.kind === 'dir' ? entries.filter((e) => !gone.has(e.p)) : library;
  for (const p of paths) selected.delete(p);
  for (const S of Object.values(hunts)) {
    for (const g of S.groups) { g.files = g.files.filter((f) => !gone.has(f.p)); for (const p of paths) S.going.get(g.id).delete(p); }
    S.groups = S.groups.filter((g) => g.files.length > 1);
    // With copies gone from elsewhere, one still has to stay.
    for (const g of S.groups) { const m = S.going.get(g.id); if (m.size >= g.files.length) m.delete(g.files[0].p); }
  }
  finding.hits = finding.hits.filter((e) => !gone.has(e.p));
}
async function trashEntries(list) {
  if (!list.length) return false;
  const what = list.length === 1 ? `«${list[0].name}»` : count(list.length, ITEMS);
  if (!await confirmBox('نقل إلى سلة المحذوفات؟', `هذا ينقل ${what} إلى سلة المحذوفات، ويمكنك الاستعادة منها.`, 'نقل إلى السلة')) return false;
  const r = await api.trash(list.map((e) => e.p));
  forget(r.gone);
  draw();
  toast(r.failed.length ? `تعذّر نقل ${count(r.failed.length, ITEMS)}. قد يكون مفتوحًا في برنامج آخر.` : 'نُقل إلى سلة المحذوفات');
  return r.gone.length > 0;
}
function drawSelection() {
  const list = chosen(), bar = $('selection');
  bar.hidden = !list.length || view.kind in PAGES;
  if (bar.hidden) return;
  const size = list.reduce((s, e) => s + e.size, 0);
  const folders = list.filter((e) => e.cat === 'folder');
  bar.replaceChildren(...[
    h('div', { class: 'what' }, list.length === 1 ? h('bdi', {}, list[0].name) : `حددت ${count(list.length, ITEMS)}`, size ? `  ${bytes(size)}` : ''),
    list.length === 1 && h('button', { onclick: () => openEntry(list[0]) }, 'فتح'),
    list.length === 1 && previewKind(list[0]) && h('button', { title: 'مسطرة المسافة', onclick: () => preview(list[0]) }, 'معاينة'),
    list.every(isHeic) && h('button', { onclick: () => convert(list) }, 'تحويل إلى JPG'),
    folders.length === list.length && h('button', { onclick: () => iconDialog(folders) }, 'تغيير الأيقونة'),
    list.length === 1 && h('button', { onclick: () => api.reveal(list[0].p) }, 'إظهار في ويندوز'),
    h('button', { class: 'danger', onclick: () => trashEntries(list) }, 'نقل إلى السلة'),
  ].filter(Boolean));
}
function contextMenu(x, y) {
  const list = chosen();
  if (!list.length) return;
  const m = $('menu');
  const item = (label, fn, cls) => h('button', { role: 'menuitem', class: cls, onclick: () => { m.hidden = true; fn(); } }, label);
  const one = list.length === 1;
  m.replaceChildren(...[
    one && item('فتح', () => openEntry(list[0])),
    one && previewKind(list[0]) && item('معاينة', () => preview(list[0])),
    list.every(isHeic) && item('تحويل إلى JPG…', () => convert(list)),
    one && list[0].cat === 'image' && item('فتح بالبرنامج الافتراضي', () => api.open(list[0].p)),
    one && parent(list[0].p) !== view.dir && item('فتح المجلد الذي يحويه', () => go({ kind: 'dir', dir: parent(list[0].p) })),
    list.every((e) => e.cat === 'folder') && item('تغيير الأيقونة…', () => iconDialog(list)),
    one && list[0].cat === 'folder' && item('البحث عن المكرر هنا', () => { go({ kind: 'dupes' }); startHunt('dupes', [list[0].p]); }),
    one && item('إظهار في ويندوز', () => api.reveal(list[0].p)),
    item('نقل إلى السلة', () => trashEntries(list), 'danger'),
  ].filter(Boolean));
  m.hidden = false;
  m.style.left = Math.max(4, Math.min(x - m.offsetWidth, innerWidth - m.offsetWidth - 4)) + 'px';
  m.style.top = Math.min(y, innerHeight - m.offsetHeight - 4) + 'px';
  m.firstElementChild.focus();
}

/* ---------- folder icons ---------- */
async function applyIcons(items) { // [{ entry, icon, color }], icon null to clear
  toast('أغيّر الأيقونات…');
  const payload = await Promise.all(items.map(async ({ entry, icon, color }) => ({
    dir: entry.p, icon: icon && { id: icon.id, color, images: await pictures(icon, color) },
  })));
  const { failed } = await api.setIcons(payload);
  for (const { entry, icon, color } of items) {
    if (failed.includes(entry.p)) continue;
    for (const e of [entry, ...library.filter((x) => x.p === entry.p)]) { if (icon) e.icon = { id: icon.id, color }; else delete e.icon; }
  }
  draw();
  const done = items.length - failed.length;
  toast(failed.length ? `تغيّرت ${done} وتعذّر تغيير ${failed.length}. قد لا يسمح ويندوز بالكتابة في تلك المجلدات.` : 'تغيّرت الأيقونة هنا وفي ويندوز. إن لم تظهر هناك فورًا فاضغط F5.');
}
function iconDialog(folders) {
  let icon = folders[0].icon ? iconById(folders[0].icon.id) : suggest(folders[0].name, icons);
  let color = folders[0].icon?.color || icon?.color || FOLDER;
  const hint = !folders[0].icon && icon;
  const grid = h('div', { class: 'lib' }), box = h('input', { type: 'search', placeholder: 'ابحث: كلود، ديسكورد، صور، فواتير…', 'aria-label': 'بحث في الأيقونات' });
  const preview = h('img', { class: 'preview', alt: 'معاينة' }), tint = h('input', { type: 'color', 'aria-label': 'لون المجلد' });
  const save = h('button', { class: 'main', onclick: () => { d.close(); applyIcons(folders.map((entry) => ({ entry, icon, color }))); } }, 'تطبيق');
  const refresh = () => {
    preview.src = folderUrl(icon, color); tint.value = color.toLowerCase(); save.disabled = !icon;
    for (const b of grid.querySelectorAll('button')) b.setAttribute('aria-pressed', String(b.dataset.id === icon?.id));
  };
  const fill = () => {
    const by = new Map();
    for (const i of search(box.value, icons)) by.set(i.group, [...(by.get(i.group) || []), i]);
    grid.replaceChildren(...[...by].flatMap(([g, list]) => [h('h3', {}, g), h('div', { class: 'grid' }, list.map((i) => h('button', {
      'data-id': i.id, onclick: () => { icon = i; color = i.color; refresh(); },
    }, h('img', { alt: '', loading: 'lazy', src: folderUrl(i, i.color) }), i.name)))]));
    if (!by.size) grid.replaceChildren(h('p', {}, 'لا توجد أيقونة بهذا الاسم.'));
    refresh();
  };
  box.addEventListener('input', fill);
  tint.addEventListener('input', () => { color = tint.value; refresh(); });
  const d = openDialog(true,
    h('h2', {}, folders.length === 1 ? `أيقونة «${folders[0].name}»` : `أيقونة ${count(folders.length, FOLDERS)}`),
    box, grid,
    h('div', { class: 'row' }, preview, h('label', {}, 'اللون ', tint), h('span', { class: 'grow' }, hint ? `مقترحة من الاسم: ${hint.name}` : ''),
      save,
      ...(folders.some((f) => f.icon) ? [h('button', { onclick: () => { d.close(); applyIcons(folders.map((entry) => ({ entry, icon: null }))); } }, 'إرجاع الأصلية')] : []),
      h('button', { onclick: () => d.close() }, 'إلغاء')));
  fill();
  grid.querySelector('[aria-pressed=true]')?.scrollIntoView({ block: 'center' });
}
function suggestDialog() {
  const found = sorted(entries.filter((e) => e.cat === 'folder' && !e.icon)).map((entry) => ({ entry, icon: suggest(entry.name, icons) })).filter((x) => x.icon);
  if (!found.length) { toast('لا توجد اقتراحات لأسماء المجلدات هنا. انقر مجلدًا بالزر الأيمن لتختار أيقونته بنفسك.'); return; }
  const checks = found.map(() => h('input', { type: 'checkbox', checked: true }));
  const d = openDialog(true, h('h2', {}, 'أيقونات مقترحة من أسماء المجلدات'),
    h('p', {}, 'أزل العلامة عمّا لا يناسبك. تظهر الأيقونات في ويندوز أيضًا.'),
    h('div', { class: 'lib' }, found.map(({ entry, icon }, i) => h('label', { class: 'pick' }, checks[i],
      h('img', { alt: '', src: folderUrl(icon, icon.color) }), h('span', {}, h('bdi', {}, entry.name)), h('small', {}, icon.name)))),
    h('div', { class: 'row' },
      h('button', { class: 'main', onclick: () => { d.close(); const y = found.filter((_, i) => checks[i].checked); if (y.length) applyIcons(y.map((x) => ({ ...x, color: x.icon.color }))); } }, 'تطبيق'),
      h('button', { onclick: () => d.close() }, 'إلغاء')));
}

/* ---------- viewer: pictures, and previews of other files ---------- */
let photo = null;
const isHeic = (e) => /\.(heic|heif|hif)$/i.test(e.name);
function previewKind(e) {
  if (e.cloud) return null; // opening it here would download it
  if (e.cat === 'image') return 'image';
  if (e.cat === 'pdf') return 'pdf';
  if (/\.(docx|docm|dotx|odt|txt|md|csv|xlsx|xlsm|ods|pptx|pptm|ppsx|odp)$/i.test(e.name)) return 'text';
  if (/\.(mp4|m4v|webm|mov|mkv)$/i.test(e.name)) return 'video';
  if (/\.(mp3|wav|m4a|aac|ogg|oga|opus|flac)$/i.test(e.name)) return 'audio';
  return null;
}
function preview(e) {
  const list = shown.filter(previewKind);
  openViewer(list.includes(e) ? list : [e], e);
}
function openViewer(list, e) { photo = { list, at: list.indexOf(e), zoom: 1, x: 0, y: 0 }; drawViewer(); }
function closeViewer() { photo?.done?.(); photo = null; $('viewer').hidden = true; $('viewer').replaceChildren(); focusItem(anchor); }
function turn(by) {
  const to = photo.at + by;
  if (to < 0 || to >= photo.list.length) return;
  photo = { ...photo, at: to, zoom: 1, x: 0, y: 0 };
  drawViewer();
}
function zoomTo(z) {
  const img = $('viewer').querySelector('.stage > img');
  if (!img) return;
  photo.zoom = Math.min(8, Math.max(1, z));
  if (photo.zoom === 1) photo.x = photo.y = 0;
  img.style.transform = `translate(${photo.x}px,${photo.y}px) scale(${photo.zoom})`;
}
function showPicture(e, stage, wait, size) {
  const img = h('img', { alt: e.name, draggable: 'false', src: pic('full', e.p),
    onload: () => { wait.remove(); size.textContent = `\u2066${img.naturalWidth}×${img.naturalHeight}\u2069  ${bytes(e.size)}`; },
    onerror: () => { img.remove(); wait.textContent = 'تعذّر فتح هذه الصورة. قد يكون الملف تالفًا أو بصيغة غير مدعومة.'; } });
  stage.append(img);
  stage.addEventListener('wheel', (w) => zoomTo(photo.zoom * (w.deltaY < 0 ? 1.2 : 1 / 1.2)), { passive: true });
  img.addEventListener('dblclick', () => zoomTo(photo.zoom > 1 ? 1 : 2.5));
  img.addEventListener('pointerdown', (p) => { if (photo.zoom > 1) img.setPointerCapture(p.pointerId); });
  img.addEventListener('pointermove', (p) => { if (img.hasPointerCapture(p.pointerId)) { photo.x += p.movementX; photo.y += p.movementY; zoomTo(photo.zoom); } });
}
function showMedia(e, stage, wait, kind) {
  const el = h(kind, { controls: true, src: pic('media', e.p), onloadedmetadata: () => wait.remove(),
    onerror: () => { el.remove(); wait.textContent = 'لا يمكن تشغيل هذه الصيغة هنا. افتح الملف ببرنامجه.'; } });
  stage.append(el);
}
async function showText(e, stage, wait) {
  const { data, error: bad } = await api.text(`t${++ids}`, e.p);
  if (!stage.isConnected) return;
  if (bad || !data?.trim()) { wait.textContent = bad ? 'تعذّرت قراءة هذا الملف. قد يكون تالفًا أو محميًا بكلمة مرور.' : 'لا يوجد نص في هذا الملف.'; return; }
  wait.remove();
  stage.append(h('div', { class: 'reader', tabindex: 0 }, h('small', {}, e.cat === 'word' || e.cat === 'excel' || e.cat === 'slides' ? 'النص فقط، دون التنسيق والصور' : ''),
    ...data.split('\n').map((l) => h('p', { dir: 'auto' }, l))));
}
let pdfjs;
async function showPdf(e, stage, wait) {
  const base = new URL('../node_modules/pdfjs-dist/', import.meta.url).href;
  let task;
  try {
    if (!pdfjs) {
      pdfjs = await import(base + 'build/pdf.min.mjs');
      pdfjs.GlobalWorkerOptions.workerSrc = base + 'build/pdf.worker.min.mjs';
    }
    task = pdfjs.getDocument({ data: await api.read(e.p), cMapUrl: base + 'cmaps/', cMapPacked: true, standardFontDataUrl: base + 'standard_fonts/', wasmUrl: base + 'wasm/', isEvalSupported: false, useSystemFonts: false });
    const doc = await task.promise;
    if (!stage.isConnected) { task.destroy(); return; }
    wait.remove();
    const pages = h('div', { class: 'pages', tabindex: 0 });
    stage.append(pages);
    const first = await doc.getPage(1), shape = first.getViewport({ scale: 1 });
    // Pages are drawn when they come near the screen.
    const watch = new IntersectionObserver(async (seen) => {
      for (const { isIntersecting, target } of seen) {
        if (!isIntersecting) continue;
        watch.unobserve(target);
        const page = await doc.getPage(+target.dataset.page), box = page.getViewport({ scale: 1 });
        const at = page.getViewport({ scale: (target.clientWidth / box.width) * Math.min(2, devicePixelRatio) });
        target.style.aspectRatio = `${box.width}/${box.height}`;
        target.width = at.width; target.height = at.height;
        await page.render({ canvas: target, canvasContext: target.getContext('2d'), viewport: at }).promise.catch(() => {});
      }
    }, { root: pages, rootMargin: '600px' });
    for (let i = 1; i <= doc.numPages; i++) {
      const c = h('canvas', { dir: 'ltr', 'data-page': i, // letters are placed from their left edge
        'aria-label': `صفحة ${i}`, style: `aspect-ratio:${shape.width}/${shape.height}` });
      pages.append(c);
      watch.observe(c);
    }
    photo.done = () => { watch.disconnect(); task.destroy(); };
  } catch (err) {
    task?.destroy();
    wait.textContent = err?.name === 'PasswordException' ? 'هذا الملف محمي بكلمة مرور. افتحه ببرنامجه.' : 'تعذّرت معاينة هذا الملف. قد يكون تالفًا.';
  }
}
function drawViewer() {
  const e = photo.list[photo.at], v = $('viewer'), kind = previewKind(e) || 'image';
  photo.done?.();
  photo.done = null;
  v.hidden = false;
  const wait = h('div', { class: 'wait' }, 'أفتح الملف…');
  const size = h('span', {}, bytes(e.size));
  const stage = h('div', { class: 'stage' }, wait,
    h('button', { class: 'side prev', 'aria-label': 'السابق', onclick: () => turn(-1), disabled: photo.at === 0 }, svg('right')),
    h('button', { class: 'side next', 'aria-label': 'التالي', onclick: () => turn(1), disabled: photo.at === photo.list.length - 1 }, svg('left')));
  v.replaceChildren(h('div', { class: 'top' },
    h('button', { class: 'icon-btn', 'aria-label': 'إغلاق', title: 'إغلاق (Esc)', onclick: closeViewer }, svg('close')),
    h('div', { class: 'title' }, h('bdi', {}, e.name), size),
    photo.list.length > 1 && h('span', {}, `${num(photo.at + 1)} من ${num(photo.list.length)}`),
    kind !== 'image' && h('button', { onclick: () => openOutside(e) }, 'فتح ببرنامجه'),
    isHeic(e) && h('button', { onclick: () => convert([e]) }, 'تحويل إلى JPG'),
    h('button', { onclick: () => api.reveal(e.p) }, 'إظهار في ويندوز'),
    h('button', { class: 'danger', onclick: deletePhoto }, 'نقل إلى السلة')), stage);
  ({ image: showPicture, pdf: showPdf, text: showText, video: showMedia, audio: showMedia })[kind](e, stage, wait, kind === 'image' ? size : kind);
  v.querySelector('button').focus();
  const next = photo.list[photo.at + 1];
  if (next?.cat === 'image') setTimeout(() => { if (photo?.list[photo.at] === e) new Image().src = pic('full', next.p); }, 400);
}
async function convert(list) {
  if (list.length > 1 && !await confirmBox(`تحويل ${count(list.length, PHOTOS)} إلى JPG؟`, 'تُحفظ نسخة JPG بجانب كل صورة ومعها تاريخ التصوير ومكانه، وتبقى صور HEIC كما هي. نسخ JPG أكبر حجمًا غالبًا.', 'تحويل')) return;
  const id = `c${++ids}`;
  converting = id;
  toast('أحوّل الصور…');
  const r = await api.toJpg(id, list.map((e) => e.p));
  converting = null;
  toast(r.failed.length ? `حُوّلت ${num(r.made.length)} وتعذّر تحويل ${num(r.failed.length)}.` : r.made.length === 1 ? `حُفظت: ${base(r.made[0])}` : `انتهى تحويل ${count(r.made.length, PHOTOS)}، وكل نسخة بجانب أصلها`);
  if (!photo) reload();
}
let converting = null;
async function deletePhoto() {
  const e = photo.list[photo.at];
  if (!await trashEntries([e])) return;
  photo.list = photo.list.filter((x) => x !== e);
  if (!photo.list.length) { closeViewer(); return; }
  photo.at = Math.min(photo.at, photo.list.length - 1);
  drawViewer();
}

/* ---------- copies: identical files, and pictures that look the same ---------- */
const HUNT = {
  dupes: {
    title: 'ابحث عن الملفات المكررة', none: 'لا توجد ملفات مكررة', busy: 'أبحث عن المكرر…', over: 'انتهى البحث عن المكرر',
    text: 'أقارن محتوى الملفات نفسه لا أسماءها، فأجد النسخ حتى لو تغيّر اسمها. لا يُحذف شيء قبل أن تراجعه وتوافق عليه.',
    hint: 'النسخة المقترح إبقاؤها هي الأقرب لأن تكون الأصلية. غيّر العلامات كما تشاء، وتبقى نسخة واحدة على الأقل دائمًا.',
  },
  similar: {
    title: 'ابحث عن الصور المتشابهة', none: 'لا توجد صور متشابهة', busy: 'أبحث عن الصور المتشابهة…', over: 'انتهى البحث عن الصور المتشابهة',
    text: 'أجد الصورة نفسها بصيغتين مثل HEIC وJPG، أو بحجم أصغر كالمرسلة عبر واتساب. قد يستغرق أول بحث وقتًا طويلًا إن كانت الصور كثيرة.',
    hint: 'راجع كل مجموعة بعينك: اللقطات المتتابعة تتشابه وهي صور مختلفة. لذلك لا أضع علامة على شيء قبل أن تطلب.',
  },
};
async function startHunt(kind, roots) {
  const id = `d${++ids}`, S = hunts[kind];
  Object.assign(S, newHunt(), { state: 'busy', id, roots });
  draw();
  const r = await api.dupes(id, roots, kind);
  if (S.id !== id) return;
  S.state = r.data ? 'done' : r.error ? 'failed' : 'idle';
  S.groups = r.data || [];
  // One copy stays in each group: the one most likely to be the original.
  for (const g of S.groups) S.going.set(g.id, new Set(kind === 'dupes' ? g.files.slice(1).map((f) => f.p) : []));
  if (view.kind === kind) draw(); else toast(HUNT[kind].over);
}
const progressText = (p) => ({
  scan: () => `قرأت ${count(p.done, FILES)}`,
  compare: () => `أقارن ${num(p.done)} من ${num(p.total)}`,
  verify: () => `أتأكد من التطابق الكامل: ${bytes(p.done)} من ${bytes(p.total)}`,
  look: () => `نظرت في ${num(p.done)} من ${num(p.total)}`,
  measure: () => `قست ${count(p.done, FILES)}، ${bytes(p.bytes)}`,
  read: () => `قرأت ${num(p.done)} من ${num(p.total)}`,
}[p.stage]());
api.onProgress((id, p) => {
  if (id === converting) { toast(`حوّلت ${num(p.done)} من ${num(p.total)}`); return; }
  const now = hunts[view.kind] || (view.kind === 'usage' ? usage : finding);
  const t = document.getElementById('busy-text'), b = document.getElementById('busy-bar');
  if (id !== now.id || now.state !== 'busy' || !t) return;
  t.textContent = progressText(p);
  if (p.total == null) b.removeAttribute('value'); else { b.max = p.total; b.value = p.done; }
});
const busyNote = (title, id) => h('div', { class: 'note' }, h('h3', {}, title), h('p', { id: 'busy-text' }, 'أقرأ الملفات'),
  h('progress', { id: 'busy-bar' }), h('div', { class: 'row', style: 'margin-top:16px' }, h('button', { class: 'outline', onclick: () => api.cancel(id) }, 'إيقاف')));
const LIMIT = 1500;
const visibleGroups = (S) => S.groups.filter((g) => !S.cat || g.cat === S.cat).slice(0, LIMIT);
function going(S) {
  const picks = [];
  let n = 0, size = 0;
  for (const g of visibleGroups(S)) {
    const marked = g.files.filter((f) => S.going.get(g.id).has(f.p));
    if (marked.length) picks.push({ id: g.id, paths: marked.map((f) => f.p) });
    n += marked.length; size += marked.reduce((x, f) => x + f.size, 0);
  }
  return { picks, n, size };
}
function drawHunt() {
  const v = $('view'), kind = view.kind, S = hunts[kind], T = HUNT[kind];
  const starts = () => [h('button', { class: 'main', onclick: () => startHunt(kind, null) }, 'ابحث في البيت كله'),
    h('button', { class: 'outline', onclick: async () => { const p = await api.pickFolder(); if (p) startHunt(kind, [p]); } }, 'اختر مجلدًا أو قرصًا')];
  if (S.state === 'idle' || S.state === 'failed') {
    v.replaceChildren(h('div', { class: 'note' }, h('h3', {}, S.state === 'failed' ? 'توقف البحث بسبب خطأ. جرّب مرة أخرى.' : T.title), h('p', {}, T.text), h('div', { class: 'row' }, starts())));
    return;
  }
  if (S.state === 'busy') { v.replaceChildren(busyNote(T.busy, S.id)); return; }
  if (!S.groups.length) {
    v.replaceChildren(h('div', { class: 'note' }, h('h3', {}, T.none), h('p', {}, S.roots ? h('bdi', {}, S.roots[0]) : 'فحصت كل مجلدات البيت.'), h('div', { class: 'row' }, starts())));
    return;
  }
  const at = v.scrollTop;
  const total = {};
  for (const g of S.groups) total[g.cat] = (total[g.cat] || 0) + 1;
  const chip = (label, cat) => h('button', { class: 'chip', 'aria-pressed': String(S.cat === cat), onclick: () => { S.cat = cat; v.scrollTop = 0; drawHunt(); } }, label);
  const action = h('button', { class: 'main', onclick: () => trashCopies(kind) });
  const update = () => { const { n, size } = going(S); action.disabled = !n; action.textContent = n ? `نقل ${count(n, COPIES)} إلى السلة (${bytes(size)})` : 'لم تحدد نسخًا'; };
  const mark = (on) => { for (const g of visibleGroups(S)) S.going.set(g.id, new Set(on ? g.files.slice(1).map((f) => f.p) : [])); drawHunt(); };
  v.replaceChildren(h('div', { class: 'dupes' },
    h('div', { class: 'top' },
      ...(kind === 'dupes' ? [chip('الكل', null), ...CATS.filter(([c]) => total[c]).map(([c, n]) => chip(`${n} ${num(total[c])}`, c))]
        : [`عدد المجموعات: ${num(S.groups.length)}`, h('button', { class: 'outline', onclick: () => mark(true) }, 'أبقِ الأفضل في كل مجموعة'), h('button', { onclick: () => mark(false) }, 'إزالة كل العلامات')]),
      h('span', { style: 'flex:1' }), h('button', { onclick: () => { S.state = 'idle'; draw(); } }, 'بحث جديد'), action),
    h('div', { class: 'top' }, T.hint, S.groups.length > LIMIT ? ` تظهر أكبر ${num(LIMIT)} مجموعة أولًا.` : ''),
    visibleGroups(S).map((g) => (kind === 'dupes' ? groupEl : photosEl)(S, g, update))));
  update();
  v.scrollTop = at;
}
/** Marks or unmarks a copy, never the last one that stays. */
function toggle(S, g, p) {
  const marks = S.going.get(g.id);
  if (marks.delete(p)) return true;
  if (marks.size + 1 < g.files.length) { marks.add(p); return true; }
  toast('يجب أن تبقى نسخة واحدة. أزل العلامة عن نسخة أخرى أولًا.');
  return false;
}
function groupEl(S, g, update) {
  const lines = h('div', { class: 'files' });
  const fill = () => lines.replaceChildren(
    h('div', { class: 'title' }, h('bdi', {}, g.files[0].name), ' ', h('span', {}, `عدد النسخ ${num(g.files.length)}، حجم الواحدة ${bytes(g.size)}`)),
    ...g.files.map((f) => {
      const goes = S.going.get(g.id).has(f.p);
      return h('div', { class: `copy${goes ? ' going' : ''}` },
        h('input', { type: 'checkbox', checked: goes, 'aria-label': `حذف ${f.p}`, onchange: (ev) => {
          if (toggle(S, g, f.p)) { fill(); update(); } else ev.target.checked = false;
        } }),
        h('span', { class: 'state' }, goes ? 'للحذف' : 'تبقى'),
        h('span', { class: 'path', title: f.p }, h('bdi', {}, f.p)),
        h('button', { onclick: () => api.reveal(f.p) }, 'إظهار'));
    }));
  fill();
  return h('div', { class: 'group', style: `--c:var(--${g.cat})` }, h('div', { class: 'pic' }, face(g.files[0])), lines);
}
function photosEl(S, g, update) {
  const box = h('div', { class: 'group photos', style: '--c:var(--image)' });
  const fill = () => box.replaceChildren(...g.files.map((f) => {
    const goes = S.going.get(g.id).has(f.p);
    return h('div', { class: `photo${goes ? ' going' : ''}` },
      h('button', { class: 'see', 'aria-label': `عرض ${f.name}`, title: f.p, onclick: () => openViewer(g.files, f) }, h('img', { alt: '', loading: 'lazy', src: pic('thumb', f.p) })),
      h('div', { class: 'name' }, h('bdi', {}, f.name)),
      h('small', {}, `${f.w ? `\u2066${f.w}×${f.h}\u2069  ` : ''}${bytes(f.size)}`),
      h('label', {}, h('input', { type: 'checkbox', checked: goes, onchange: (ev) => { if (toggle(S, g, f.p)) { fill(); update(); } else ev.target.checked = false; } }), goes ? 'للحذف' : 'تبقى'));
  }));
  fill();
  return box;
}
async function trashCopies(kind) {
  const S = hunts[kind], { picks, n, size } = going(S);
  if (!await confirmBox(`نقل ${count(n, COPIES)} إلى السلة؟`, `تبقى نسخة من كل ملف في مكانها. تتحرر المساحة (${bytes(size)}) بعد أن تفرغ سلة المحذوفات من ويندوز، ويمكنك استعادة أي ملف قبل ذلك.`, 'نقل إلى السلة')) return;
  toast('أنقل النسخ إلى السلة…');
  const r = await api.trashDupes(picks);
  forget(r.gone);
  draw();
  toast(r.failed.length ? `نُقلت ${num(r.gone.length)}، وبقيت ${num(r.failed.length)} لأنها تغيّرت بعد البحث أو مفتوحة في برنامج آخر.` : `انتهى نقل ${count(r.gone.length, COPIES)}. أفرغ سلة المحذوفات لتتحرر المساحة.`);
}

/* ---------- what fills the disk ---------- */
async function measure(dir) {
  const id = `u${++ids}`;
  Object.assign(usage, { state: 'busy', id, root: dir, dir, tab: 'folders' });
  draw();
  const r = await api.usage(id, dir);
  if (usage.id !== id) return;
  usage.state = r.data ? 'done' : r.error ? 'failed' : 'idle';
  usage.sum = r.data;
  if (r.data) { usage.root = r.data.root; await openUsage(r.data.root); } else if (view.kind === 'usage') draw();
}
async function openUsage(dir) {
  const r = await api.usageDir(`v${++ids}`, dir);
  if (r.error) { toast('تعذّرت قراءة هذا المجلد.'); return; }
  Object.assign(usage, { dir, list: r.data });
  if (view.kind === 'usage') { $('view').scrollTop = 0; draw(); }
}
function drawUsage() {
  const v = $('view');
  if (usage.state === 'busy') { v.replaceChildren(busyNote('أقيس الأحجام…', usage.id)); return; }
  if (usage.state !== 'done' || !usage.list) {
    v.replaceChildren(h('div', { class: 'note' }, h('h3', {}, usage.state === 'failed' ? 'توقف القياس بسبب خطأ. جرّب مرة أخرى.' : 'اعرف ما يملأ القرص'),
      h('p', {}, 'أقيس كل المجلدات وأرتبها من الأكبر، وأعرض أكبر 100 ملف. القياس لا يغيّر شيئًا.'),
      h('div', { class: 'row' }, drives.map((d, i) => h('button', { class: i ? 'outline' : 'main', onclick: () => measure(d) }, d === '/' ? 'النظام' : `القرص ${d[0]}`)),
        h('button', { class: 'outline', onclick: async () => { const p = await api.pickFolder(); if (p) measure(p); } }, 'اختر مجلدًا'))));
    return;
  }
  const { sum, list, dir, root, tab } = usage;
  const items = tab === 'folders' ? list.items : sum.big;
  const top = Math.max(1, items[0]?.size || 1);
  const crumbs = [];
  for (let d = dir; ; d = parent(d)) { crumbs.unshift(d); if (d === root || parent(d) === d) break; }
  const tabBtn = (id, label) => h('button', { class: 'chip', 'aria-pressed': String(tab === id), onclick: () => { usage.tab = id; v.scrollTop = 0; drawUsage(); } }, label);
  v.replaceChildren(h('div', { class: 'dupes' },
    h('div', { class: 'top' }, tabBtn('folders', 'المجلدات'), tabBtn('files', 'أكبر الملفات'),
      h('span', { style: 'flex:1' }, `${bytes(sum.total)} في ${count(sum.files, FILES)}`), h('button', { onclick: () => { usage.state = 'idle'; draw(); } }, 'قياس جديد')),
    sum.unreadable > 0 && h('div', { class: 'top' }, `لم يسمح ويندوز بقراءة ${count(sum.unreadable, FOLDERS)}، فأحجامها غير محسوبة.`),
    tab === 'folders' && h('div', { class: 'top' }, crumbs.flatMap((d, i) => [i ? '‹' : null, h('button', { disabled: d === dir, onclick: () => openUsage(d) }, h('bdi', {}, base(d)))])),
    items.length ? items.map((e) => h('div', { class: 'use' },
      h(e.folder ? 'button' : 'div', { class: 'what', title: e.p, onclick: e.folder ? () => openUsage(e.p) : null },
        h('span', { class: 'name' }, h('bdi', {}, e.name), tab === 'files' && h('small', {}, h('bdi', {}, parent(e.p)))),
        h('span', { class: 'bar' }, h('i', { style: `width:${Math.max(0.5, (e.size / top) * 100)}%;background:var(--${e.folder ? 'folder' : 'other'})` })),
        h('span', { class: 'size' }, bytes(e.size))),
      h('button', { onclick: () => api.reveal(e.p) }, 'إظهار'),
      e.system ? h('small', { class: 'sys', title: 'يخص ويندوز أو البرامج. حذفه يدويًا قد يعطّلها.' }, 'للنظام') : h('button', { class: 'danger', onclick: () => trashUsage(e) }, 'حذف')))
      : h('p', { class: 'top' }, 'هذا المجلد فارغ.')));
}
async function trashUsage(e) {
  if (!await trashEntries([{ ...e, cat: e.folder ? 'folder' : 'other' }])) return;
  usage.sum = (await api.usageRemoved(`r${++ids}`, e.p, e.size)).data || usage.sum;
  await openUsage(usage.dir);
}

/* ---------- searching inside files ---------- */
async function searchInside() {
  const q = $('search').value.trim();
  if (!q) return;
  const dir = view.kind === 'dir' ? view.dir : null, id = `s${++ids}`;
  if (finding.state === 'busy') api.cancel(finding.id);
  Object.assign(finding, { state: 'busy', id, hits: [], q, dir, sum: null });
  go({ kind: 'find', q, dir });
  const r = await api.search(id, dir && [dir], q);
  if (finding.id !== id) return;
  finding.state = 'done';
  finding.sum = r.data;
  if (view.kind === 'find') draw();
}
api.onHit((id, e) => {
  if (id !== finding.id) return;
  finding.hits.push(e);
  const list = document.getElementById('hits');
  if (list && finding.hits.length <= 500) list.append(hitEl(e));
});
const hitEl = (e) => h('div', { class: 'hit', style: `--c:var(--${e.cat})` },
  h('button', { class: 'what', onclick: () => (previewKind(e) ? openViewer(finding.hits, e) : openOutside(e)) },
    h('b', {}, h('bdi', {}, e.name)), h('small', {}, h('bdi', {}, parent(e.p))),
    h('span', { dir: 'auto' }, '…', e.hit.before, h('mark', {}, e.hit.hit), e.hit.after, '…')),
  h('button', { onclick: () => openOutside(e) }, 'فتح'), h('button', { onclick: () => go({ kind: 'dir', dir: parent(e.p) }) }, 'مجلده'));
function drawFind() {
  const v = $('view'), F = finding, at = v.scrollTop;
  const where = F.dir ? `في «${base(F.dir)}»` : 'في البيت';
  v.replaceChildren(h('div', { class: 'dupes' },
    F.state === 'busy' ? busyNote(`أبحث ${where}…`, F.id)
      : h('div', { class: 'top' }, F.sum?.stopped ? 'توقف البحث قبل أن يكتمل.' : F.hits.length ? `الملفات التي وجدتها ${where}: ${num(F.hits.length)}` : '',
        F.hits.length > 500 && ' تظهر أول 500.', F.sum?.unread > 0 && ` تعذّرت قراءة ${count(F.sum.unread, FILES)} (تالفة أو محمية بكلمة مرور).`),
    F.state === 'done' && !F.hits.length && h('div', { class: 'note' }, h('h3', {}, `لم أجد «${F.q}» ${where}`),
      h('p', {}, 'أبحث في وورد وإكسل وباوربوينت وPDF والنصوص. لا أقرأ الصور ولا PDF الممسوح ضوئيًا ولا الصيغ القديمة doc وxls وppt.')),
    h('div', { id: 'hits' }, F.hits.slice(0, 500).map(hitEl))));
  v.scrollTop = at;
}

/* ---------- tidying the downloads folder ---------- */
async function tidyDialog() {
  const p = await api.tidyPlan();
  const by = new Map();
  for (const m of p.moves) by.set(m.folder, (by.get(m.folder) || 0) + 1);
  const auto = h('input', { type: 'checkbox', checked: p.auto, onchange: () => { api.tidyAuto(auto.checked); toast(auto.checked ? 'سأرتب كل ملف جديد بعد أن يكتمل تنزيله' : 'توقف الترتيب التلقائي'); } });
  const act = async (fn, text) => { d.close(); const r = await fn(); toast(text(r)); reload(); };
  const d = openDialog(false, h('h2', {}, 'ترتيب التنزيلات'),
    h('p', {}, p.moves.length ? `عدد الملفات خارج المجلدات في التنزيلات: ${num(p.moves.length)}. ينتقل كل نوع إلى مجلده:` : 'لا توجد ملفات تحتاج إلى ترتيب في مجلد التنزيلات.'),
    h('ul', {}, [...by].map(([f, n]) => h('li', {}, `${f}: ${num(n)}`))),
    p.moves.length > 0 && h('p', {}, 'هذا ينقل الملفات فعلًا داخل مجلد التنزيلات، ولا يحذف شيئًا. يمكنك التراجع عنه.'),
    h('label', { class: 'auto' }, auto, h('span', {}, 'رتّب كل ملف جديد تلقائيًا', h('small', {}, 'يبقى البرنامج يعمل بجانب الساعة بعد إغلاق نافذته، ويبدأ مع ويندوز. لا يمسّ الملفات الموجودة الآن.'))),
    h('div', { class: 'row' },
      p.moves.length > 0 && h('button', { class: 'main', onclick: () => act(api.tidy, (r) => (r.failed.length ? `رُتّبت ${num(r.done.length)}، وبقيت ${num(r.failed.length)} لأنها مفتوحة.` : `انتهى ترتيب ${count(r.done.length, FILES)}`)) }, 'رتّب الآن'),
      p.canUndo && h('button', { class: 'outline', onclick: () => act(api.tidyUndo, (r) => (r.failed.length ? `تعذّر إرجاع ${count(r.failed.length, FILES)}.` : 'عادت الملفات إلى أماكنها')) }, 'تراجع عن آخر ترتيب'),
      h('button', { onclick: () => d.close() }, 'إغلاق')));
}
api.onTidied((n) => { toast(`انتهى ترتيب ${count(n, FILES)} في التنزيلات`); if (view.kind !== 'dir') readHome(); });

/* ---------- events ---------- */
$('back').append(svg('right')); $('forward').append(svg('left')); $('reload').append(svg('reload'));
$('back').onclick = () => step(past, future);
$('forward').onclick = () => step(future, past);
const reload = () => { if (view.kind === 'dir') show({ ...view, scroll: $('view').scrollTop }); else if (!(view.kind in PAGES)) readHome(); };
$('reload').onclick = reload;
$('deep').onclick = searchInside;
$('search').onkeydown = (ev) => { if (ev.key === 'Enter') searchInside(); };
$('search').oninput = () => { $('view').scrollTop = 0; draw(); };
$('sort').onchange = draw;
$('view').addEventListener('scroll', () => { if (rows.length) paint(); }, { passive: true });
let resizing;
addEventListener('resize', () => { clearTimeout(resizing); resizing = setTimeout(() => { if (!(view.kind in PAGES)) draw(); }, 80); });
const indexOf = (ev) => { const el = ev.target.closest?.('.item'); return el ? +el.dataset.i : -1; };
$('view').addEventListener('click', (ev) => {
  const i = indexOf(ev);
  if (i >= 0) pick(i, { ctrl: ev.ctrlKey || ev.metaKey, shift: ev.shiftKey });
  else if (selected.size && !ev.target.closest('button')) { selected.clear(); markSelection(); }
});
$('view').addEventListener('dblclick', (ev) => { const i = indexOf(ev); if (i >= 0) openEntry(shown[i]); });
$('view').addEventListener('contextmenu', (ev) => {
  const i = indexOf(ev);
  if (i < 0) return;
  ev.preventDefault();
  if (!selected.has(shown[i].p)) pick(i);
  contextMenu(ev.clientX, ev.clientY);
});
addEventListener('mousedown', (ev) => { if (!ev.target.closest?.('#menu')) $('menu').hidden = true; });
addEventListener('mouseup', (ev) => { if (photo || $('dialog').open) return; if (ev.button === 3) step(past, future); if (ev.button === 4) step(future, past); });
addEventListener('keydown', (ev) => {
  if ($('dialog').open) return;
  if (!$('menu').hidden) {
    const items = [...$('menu').children], at = items.indexOf(document.activeElement);
    if (ev.key === 'Escape') { $('menu').hidden = true; focusItem(anchor); }
    if (ev.key === 'ArrowDown' || ev.key === 'ArrowUp') { ev.preventDefault(); items[(at + (ev.key === 'ArrowDown' ? 1 : -1) + items.length) % items.length].focus(); }
    return;
  }
  if (photo) {
    if (ev.key === 'Escape' || (ev.key === ' ' && !/VIDEO|AUDIO|BUTTON/.test(ev.target.tagName))) { ev.preventDefault(); closeViewer(); return; }
    if (/VIDEO|AUDIO/.test(ev.target.tagName)) return; // its own keys
    if (ev.key === 'ArrowLeft') turn(1);
    if (ev.key === 'ArrowRight') turn(-1);
    if (ev.key === '+' || ev.key === '=') zoomTo(photo.zoom * 1.3);
    if (ev.key === '-') zoomTo(photo.zoom / 1.3);
    if (ev.key === 'Delete') deletePhoto();
    return;
  }
  if (ev.key === 'F5') { ev.preventDefault(); reload(); return; }
  if (ev.ctrlKey && ev.code === 'KeyF') { ev.preventDefault(); $('search').focus(); return; }
  if (ev.altKey && ev.key === 'ArrowLeft') { step(past, future); return; }
  if (ev.altKey && ev.key === 'ArrowRight') { step(future, past); return; }
  if (/INPUT|SELECT/.test(ev.target.tagName) || view.kind in PAGES) return;
  if (ev.key === 'Backspace' && view.kind === 'dir') { go({ kind: 'dir', dir: parent(view.dir) }); return; }
  if (ev.ctrlKey && ev.code === 'KeyA') { ev.preventDefault(); selected = new Set(shown.map((e) => e.p)); markSelection(); return; }
  if (ev.target.closest('button') || !shown.length) return;
  const to = { ArrowLeft: 1, ArrowRight: -1, ArrowDown: columns, ArrowUp: -columns }[ev.key];
  if (to) { ev.preventDefault(); pick(Math.max(0, Math.min(shown.length - 1, anchor + to))); }
  if (ev.key === ' ' && shown[anchor]) { ev.preventDefault(); if (previewKind(shown[anchor])) preview(shown[anchor]); return; }
  if (ev.key === 'Enter' && shown[anchor]) openEntry(shown[anchor]);
  if (ev.key === 'Delete') trashEntries(chosen());
  if (ev.key === 'Escape') { selected.clear(); markSelection(); }
});

/** A file or folder opened from Windows, e.g. by double-clicking a HEIC photo. */
async function openTarget({ p, folder }) {
  if ($('dialog').open) $('dialog').close();
  if (photo) closeViewer();
  const dir = folder ? p : parent(p);
  past.push({ ...view, scroll: $('view').scrollTop });
  await show({ kind: 'dir', dir });
  if (folder) return;
  const i = shown.findIndex((e) => e.p.toLowerCase() === p.toLowerCase());
  if (i < 0) return;
  pick(i);
  if (shown[i].cat === 'image') openEntry(shown[i]);
}
api.onOpenTarget(openTarget);

icons = await (await fetch('icons.json')).json();
const s = await api.start();
({ home, drives, sep } = s);
draw();
if (s.target) await openTarget(s.target);
readHome();
