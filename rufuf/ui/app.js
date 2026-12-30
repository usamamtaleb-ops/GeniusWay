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
const FILES = ['ملف واحد', 'ملفان', 'ملفات', 'ملفًا'];
const ITEMS = ['عنصر واحد', 'عنصران', 'عناصر', 'عنصرًا'];
const COPIES = ['نسخة واحدة', 'نسختان', 'نسخ', 'نسخة'];
const FOLDERS = ['مجلد واحد', 'مجلدان', 'مجلدات', 'مجلدًا'];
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
const dupes = { state: 'idle', roots: null, groups: [], going: new Map(), cat: null };
const iconById = (id) => icons.find((i) => i.id === id);

/* ---------- navigation ---------- */
const same = (a, b) => a.kind === b.kind && a.dir === b.dir && a.cat === b.cat;
function go(next, { replace } = {}) {
  if (!replace && !same(next, view)) { past.push({ ...view, scroll: $('view').scrollTop }); future.length = 0; }
  show(next);
}
function step(from, to) {
  if (!from.length) return;
  to.push({ ...view, scroll: $('view').scrollTop });
  show(from.pop());
}
async function show(next) {
  view = next;
  selected.clear();
  error = null;
  $('search').value = '';
  if (view.kind === 'dir') {
    entries = [];
    draw();
    const r = await api.list(`l${++ids}`, view.dir);
    if (view !== next) return; // already elsewhere
    if (r.error) error = r.error; else entries = r.data;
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
  if (id !== libraryId) return;
  for (const e of batch) library.push(e);
  drawSoon ||= setTimeout(() => { drawSoon = null; if (view.kind !== 'dupes') draw(); else drawNav(); }, 600);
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
    btn('الملفات المكررة', { kind: 'dupes' }),
    h('h2', {}, 'حسب النوع'),
    ...CATS.filter(([id]) => n[id]).map(([id, name]) => btn(name, { kind: 'cat', cat: id }, { color: id, count: n[id] })),
    h('h2', {}, 'الأماكن'),
    ...home.map((d) => btn(PLACES[base(d).toLowerCase()] || base(d), { kind: 'dir', dir: d }, { title: d })),
    ...drives.map((d) => btn(d === '/' ? 'النظام' : `القرص ${d[0]}`, { kind: 'dir', dir: d })),
    h('button', { onclick: editHome }, 'مجلدات البيت…'));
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
      'aria-selected': String(selected.has(e.p)), title: `${e.name}\n${e.cat === 'folder' ? '' : bytes(e.size) + (e.cloud ? ' (على OneDrive فقط)' : '')}`,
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
  $('search').hidden = $('sort').hidden = view.kind === 'dupes';
  if (view.kind === 'dupes') { rows = []; live.clear(); drawDupes(); return; }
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
  if ($('search').value.trim()) return note('لا يوجد اسم مطابق', 'جرّب كلمة أقصر، أو ابحث من البيت لتشمل كل مجلداتك.');
  if (view.kind === 'dir') return note('هذا المجلد فارغ');
  if (walking) return note('أقرأ ملفاتك…');
  return note('لا توجد ملفات في البيت', 'أضف المجلدات التي تحفظ فيها ملفاتك.', h('button', { class: 'main', onclick: editHome }, 'إضافة مجلد'));
}
function drawWhere() {
  const w = $('where');
  if (view.kind !== 'dir') { w.replaceChildren({ home: 'البيت', dupes: 'الملفات المكررة', cat: catName[view.cat] }[view.kind]); return; }
  const parts = [];
  for (let d = view.dir; ; d = parent(d)) { parts.unshift(d); if (parent(d) === d || parent(d).length >= d.length) break; }
  w.replaceChildren(...parts.flatMap((d, i) => [i ? h('span', { class: 'sep' }, '‹') : null,
    h('button', { title: d, onclick: () => go({ kind: 'dir', dir: d }) }, h('bdi', {}, base(d)))]).filter(Boolean));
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
  const problem = await api.open(e.p);
  if (problem) toast(`لم يُفتح الملف. قد لا يوجد على الجهاز برنامج يفتح ${ext(e.name)}.`);
}
function forget(paths) {
  const gone = new Set(paths);
  library = library.filter((e) => !gone.has(e.p));
  entries = view.kind === 'dir' ? entries.filter((e) => !gone.has(e.p)) : library;
  for (const p of paths) selected.delete(p);
}
async function trashEntries(list) {
  if (!list.length) return false;
  const what = list.length === 1 ? `«${list[0].name}»` : count(list.length, ITEMS);
  if (!await confirmBox('نقل إلى سلة المحذوفات؟', `سيُنقل ${what} إلى سلة المحذوفات، ويمكنك استعادته منها.`, 'نقل إلى السلة')) return false;
  const r = await api.trash(list.map((e) => e.p));
  forget(r.gone);
  draw();
  toast(r.failed.length ? `تعذّر نقل ${count(r.failed.length, ITEMS)}. قد يكون مفتوحًا في برنامج آخر.` : 'نُقل إلى سلة المحذوفات');
  return r.gone.length > 0;
}
function drawSelection() {
  const list = chosen(), bar = $('selection');
  bar.hidden = !list.length || view.kind === 'dupes';
  if (bar.hidden) return;
  const size = list.reduce((s, e) => s + e.size, 0);
  const folders = list.filter((e) => e.cat === 'folder');
  bar.replaceChildren(...[
    h('div', { class: 'what' }, list.length === 1 ? h('bdi', {}, list[0].name) : count(list.length, ITEMS), size ? `  ${bytes(size)}` : ''),
    list.length === 1 && h('button', { onclick: () => openEntry(list[0]) }, 'فتح'),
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
    one && list[0].cat === 'image' && item('فتح بالبرنامج الافتراضي', () => api.open(list[0].p)),
    one && list[0].cat !== 'folder' && view.kind !== 'dir' && item('فتح المجلد الذي يحويه', () => go({ kind: 'dir', dir: parent(list[0].p) })),
    list.every((e) => e.cat === 'folder') && item('تغيير الأيقونة…', () => iconDialog(list)),
    one && list[0].cat === 'folder' && item('البحث عن المكرر هنا', () => { go({ kind: 'dupes' }); startDupes([list[0].p]); }),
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

/* ---------- picture viewer ---------- */
let photo = null;
function openViewer(list, e) { photo = { list, at: list.indexOf(e), zoom: 1, x: 0, y: 0 }; drawViewer(); }
function closeViewer() { photo = null; $('viewer').hidden = true; $('viewer').replaceChildren(); focusItem(anchor); }
function turn(by) {
  const to = photo.at + by;
  if (to < 0 || to >= photo.list.length) return;
  photo = { ...photo, at: to, zoom: 1, x: 0, y: 0 };
  drawViewer();
}
function zoomTo(z) {
  photo.zoom = Math.min(8, Math.max(1, z));
  if (photo.zoom === 1) photo.x = photo.y = 0;
  const img = $('viewer').querySelector('.stage img');
  if (img) img.style.transform = `translate(${photo.x}px,${photo.y}px) scale(${photo.zoom})`;
}
function drawViewer() {
  const e = photo.list[photo.at], v = $('viewer');
  v.hidden = false;
  const wait = h('div', { class: 'wait' }, 'أفتح الصورة…');
  const img = h('img', { alt: e.name, draggable: 'false', src: pic('full', e.p),
    onload: () => { wait.remove(); size.textContent = `\u2066${img.naturalWidth}×${img.naturalHeight}\u2069  ${bytes(e.size)}`; },
    onerror: () => { img.remove(); wait.textContent = 'تعذّر فتح هذه الصورة. قد يكون الملف تالفًا أو بصيغة غير مدعومة.'; } });
  const size = h('span', {});
  const stage = h('div', { class: 'stage' }, wait, img,
    h('button', { class: 'side prev', 'aria-label': 'السابقة', onclick: () => turn(-1), disabled: photo.at === 0 }, svg('right')),
    h('button', { class: 'side next', 'aria-label': 'التالية', onclick: () => turn(1), disabled: photo.at === photo.list.length - 1 }, svg('left')));
  stage.addEventListener('wheel', (w) => zoomTo(photo.zoom * (w.deltaY < 0 ? 1.2 : 1 / 1.2)), { passive: true });
  img.addEventListener('dblclick', () => zoomTo(photo.zoom > 1 ? 1 : 2.5));
  img.addEventListener('pointerdown', (p) => { if (photo.zoom > 1) img.setPointerCapture(p.pointerId); });
  img.addEventListener('pointermove', (p) => { if (img.hasPointerCapture(p.pointerId)) { photo.x += p.movementX; photo.y += p.movementY; zoomTo(photo.zoom); } });
  v.replaceChildren(h('div', { class: 'top' },
    h('button', { class: 'icon-btn', 'aria-label': 'إغلاق', title: 'إغلاق (Esc)', onclick: closeViewer }, svg('close')),
    h('div', { class: 'title' }, h('bdi', {}, e.name), size),
    photo.list.length > 1 && h('span', {}, `${num(photo.at + 1)} من ${num(photo.list.length)}`),
    h('button', { onclick: () => api.reveal(e.p) }, 'إظهار في ويندوز'),
    h('button', { class: 'danger', onclick: deletePhoto }, 'نقل إلى السلة')), stage);
  v.querySelector('button').focus();
  const next = photo.list[photo.at + 1];
  if (next) setTimeout(() => { if (photo?.list[photo.at] === e) new Image().src = pic('full', next.p); }, 400);
}
async function deletePhoto() {
  const e = photo.list[photo.at];
  if (!await trashEntries([e])) return;
  photo.list = photo.list.filter((x) => x !== e);
  if (!photo.list.length) { closeViewer(); return; }
  photo.at = Math.min(photo.at, photo.list.length - 1);
  drawViewer();
}

/* ---------- duplicates ---------- */
async function startDupes(roots) {
  const id = `d${++ids}`;
  Object.assign(dupes, { state: 'busy', id, roots, groups: [], going: new Map(), cat: null, progress: null });
  draw();
  const r = await api.dupes(id, roots);
  if (dupes.id !== id) return;
  dupes.state = r.data ? 'done' : r.error ? 'failed' : 'idle';
  dupes.groups = r.data || [];
  // One copy stays in each group: the one most likely to be the original.
  for (const g of dupes.groups) dupes.going.set(g.id, new Set(g.files.slice(1).map((f) => f.p)));
  if (view.kind === 'dupes') draw(); else toast('انتهى البحث عن المكرر');
}
api.onProgress((id, p) => {
  if (id !== dupes.id || dupes.state !== 'busy') return;
  dupes.progress = p;
  const t = document.getElementById('dupe-text'), b = document.getElementById('dupe-bar');
  if (!t) return;
  t.textContent = p.stage === 'scan' ? `قرأت ${count(p.done, FILES)}` : p.stage === 'compare' ? `أقارن ${num(p.done)} من ${num(p.total)}` : `أتأكد من التطابق الكامل: ${bytes(p.done)} من ${bytes(p.total)}`;
  if (p.stage === 'scan') b.removeAttribute('value'); else { b.max = p.total; b.value = p.done; }
});
const LIMIT = 1500;
const visibleGroups = () => dupes.groups.filter((g) => !dupes.cat || g.cat === dupes.cat).slice(0, LIMIT);
function going() {
  const picks = [];
  let n = 0, size = 0;
  for (const g of visibleGroups()) {
    const paths = [...dupes.going.get(g.id)];
    if (paths.length) picks.push({ id: g.id, paths });
    n += paths.length; size += paths.length * g.size;
  }
  return { picks, n, size };
}
function drawDupes() {
  const v = $('view');
  const pickAndStart = async () => { const p = await api.pickFolder(); if (p) startDupes([p]); };
  const starts = () => [h('button', { class: 'main', onclick: () => startDupes(null) }, 'ابحث في البيت كله'), h('button', { class: 'outline', onclick: pickAndStart }, 'اختر مجلدًا أو قرصًا')];
  if (dupes.state === 'idle' || dupes.state === 'failed') {
    v.replaceChildren(h('div', { class: 'note' }, h('h3', {}, dupes.state === 'failed' ? 'توقف البحث بسبب خطأ. جرّب مرة أخرى.' : 'ابحث عن الملفات المكررة'),
      h('p', {}, 'أقارن محتوى الملفات نفسه لا أسماءها، فأجد النسخ حتى لو تغيّر اسمها. لا يُحذف شيء قبل أن تراجعه وتوافق عليه.'), h('div', { class: 'row' }, starts())));
    return;
  }
  if (dupes.state === 'busy') {
    v.replaceChildren(h('div', { class: 'note' }, h('h3', {}, 'أبحث عن المكرر…'), h('p', { id: 'dupe-text' }, 'أقرأ الملفات'),
      h('progress', { id: 'dupe-bar' }), h('div', { class: 'row', style: 'margin-top:16px' }, h('button', { class: 'outline', onclick: () => api.cancel(dupes.id) }, 'إيقاف'))));
    return;
  }
  if (!dupes.groups.length) {
    v.replaceChildren(h('div', { class: 'note' }, h('h3', {}, 'لا توجد ملفات مكررة'), h('p', {}, dupes.roots ? h('bdi', {}, dupes.roots[0]) : 'فحصت كل مجلدات البيت.'), h('div', { class: 'row' }, starts())));
    return;
  }
  const at = v.scrollTop;
  const total = {};
  for (const g of dupes.groups) total[g.cat] = (total[g.cat] || 0) + 1;
  const chip = (label, cat) => h('button', { class: 'chip', 'aria-pressed': String(dupes.cat === cat), onclick: () => { dupes.cat = cat; v.scrollTop = 0; drawDupes(); } }, label);
  const action = h('button', { class: 'main', onclick: trashDupes });
  const update = () => { const { n, size } = going(); action.disabled = !n; action.textContent = n ? `نقل ${count(n, COPIES)} إلى السلة (${bytes(size)})` : 'لم تحدد نسخًا'; };
  const inView = visibleGroups();
  v.replaceChildren(h('div', { class: 'dupes' },
    h('div', { class: 'top' }, chip('الكل', null), ...CATS.filter(([c]) => total[c]).map(([c, n]) => chip(`${n} ${num(total[c])}`, c)),
      h('span', { style: 'flex:1' }), h('button', { onclick: () => { dupes.state = 'idle'; draw(); } }, 'بحث جديد'), action),
    h('div', { class: 'top' }, 'النسخة المقترح إبقاؤها هي الأقرب لأن تكون الأصلية. غيّر العلامات كما تشاء، وتبقى نسخة واحدة على الأقل دائمًا.',
      dupes.groups.length > LIMIT ? ` تظهر أكبر ${num(LIMIT)} مجموعة أولًا.` : ''),
    inView.map((g) => groupEl(g, update))));
  update();
  v.scrollTop = at;
}
function groupEl(g, update) {
  const marks = dupes.going.get(g.id);
  const lines = h('div', { class: 'files' });
  const fill = () => lines.replaceChildren(
    h('div', { class: 'title' }, h('bdi', {}, g.files[0].name), ' ', h('span', {}, `${count(g.files.length, COPIES)}، حجم الواحدة ${bytes(g.size)}`)),
    ...g.files.map((f) => {
      const goes = marks.has(f.p);
      return h('div', { class: `copy${goes ? ' going' : ''}` },
        h('input', { type: 'checkbox', checked: goes, 'aria-label': `حذف ${f.p}`, onchange: (ev) => {
          if (!ev.target.checked) marks.delete(f.p);
          else if (marks.size + 1 < g.files.length) marks.add(f.p);
          else { ev.target.checked = false; toast('يجب أن تبقى نسخة واحدة. أزل العلامة عن نسخة أخرى أولًا.'); return; }
          fill(); update();
        } }),
        h('span', { class: 'state' }, goes ? 'للحذف' : 'تبقى'),
        h('span', { class: 'path', title: f.p }, h('bdi', {}, f.p)),
        h('button', { onclick: () => api.reveal(f.p) }, 'إظهار'));
    }));
  fill();
  return h('div', { class: 'group', style: `--c:var(--${g.cat})` }, h('div', { class: 'pic' }, face(g.files[0])), lines);
}
async function trashDupes() {
  const { picks, n, size } = going();
  if (!await confirmBox(`نقل ${count(n, COPIES)} إلى السلة؟`, `تبقى نسخة من كل ملف في مكانها. تتحرر المساحة (${bytes(size)}) بعد أن تفرغ سلة المحذوفات من ويندوز، ويمكنك استعادة أي ملف قبل ذلك.`, 'نقل إلى السلة')) return;
  toast('أنقل النسخ إلى السلة…');
  const r = await api.trashDupes(picks);
  const gone = new Set(r.gone);
  forget(r.gone);
  for (const g of dupes.groups) { g.files = g.files.filter((f) => !gone.has(f.p)); for (const p of [...dupes.going.get(g.id)]) if (gone.has(p)) dupes.going.get(g.id).delete(p); }
  dupes.groups = dupes.groups.filter((g) => g.files.length > 1);
  draw();
  toast(r.failed.length ? `نُقلت ${num(r.gone.length)}، وبقيت ${num(r.failed.length)} لأنها تغيّرت بعد البحث أو مفتوحة في برنامج آخر.` : `نُقلت ${count(r.gone.length, COPIES)}. أفرغ سلة المحذوفات لتتحرر المساحة.`);
}

/* ---------- events ---------- */
$('back').append(svg('right')); $('forward').append(svg('left')); $('reload').append(svg('reload'));
$('back').onclick = () => step(past, future);
$('forward').onclick = () => step(future, past);
const reload = () => { if (view.kind === 'dir') show({ ...view, scroll: $('view').scrollTop }); else if (view.kind !== 'dupes') readHome(); };
$('reload').onclick = reload;
$('search').oninput = () => { $('view').scrollTop = 0; draw(); };
$('sort').onchange = draw;
$('view').addEventListener('scroll', () => { if (rows.length) paint(); }, { passive: true });
let resizing;
addEventListener('resize', () => { clearTimeout(resizing); resizing = setTimeout(() => { if (view.kind !== 'dupes') draw(); }, 80); });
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
    if (ev.key === 'Escape') closeViewer();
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
  if (/INPUT|SELECT/.test(ev.target.tagName) || view.kind === 'dupes') return;
  if (ev.key === 'Backspace' && view.kind === 'dir') { go({ kind: 'dir', dir: parent(view.dir) }); return; }
  if (ev.ctrlKey && ev.code === 'KeyA') { ev.preventDefault(); selected = new Set(shown.map((e) => e.p)); markSelection(); return; }
  if (ev.target.closest('button') || !shown.length) return;
  const to = { ArrowLeft: 1, ArrowRight: -1, ArrowDown: columns, ArrowUp: -columns }[ev.key];
  if (to) { ev.preventDefault(); pick(Math.max(0, Math.min(shown.length - 1, anchor + to))); }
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
