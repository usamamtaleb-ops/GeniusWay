'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { walk, listDir } = require('../lib/scan');
const { findDuplicates, verifyDeletion } = require('../lib/duplicates');
const { categoryOf } = require('../lib/categories');
const { withIcon, withoutIcon, makeIco, setFolderIcon, clearFolderIcon, readFolderIcon } = require('../lib/foldericon');

const temp = (t) => {
  const d = fs.mkdtempSync(path.join(os.tmpdir(), 'rufuf-'));
  t.after(() => fs.rmSync(d, { recursive: true, force: true }));
  return d;
};
const put = (root, name, content) => {
  const p = path.join(root, name);
  fs.mkdirSync(path.dirname(p), { recursive: true });
  fs.writeFileSync(p, content);
  return p;
};
const all = async (...roots) => { const out = []; await walk(roots, { onBatch: (b) => out.push(...b) }); return out; };

test('each type goes to its shelf', () => {
  assert.equal(categoryOf('IMG_1.HEIC'), 'image');
  assert.equal(categoryOf('تقرير.docx'), 'word');
  assert.equal(categoryOf('a.pdf'), 'pdf');
  assert.equal(categoryOf('setup.exe'), 'other');
  assert.equal(categoryOf('noextension'), 'other');
});

test('walking skips program folders and nested roots are counted once', async (t) => {
  const d = temp(t);
  put(d, 'a/b/1.pdf', 'x'); put(d, 'AppData/2.pdf', 'x'); put(d, 'desktop.ini', 'x');
  const found = await all(d, path.join(d, 'a'));
  assert.deepEqual(found.filter((e) => e.cat !== 'folder').map((e) => e.name), ['1.pdf']);
});

test('duplicates are found by content, not by name', async (t) => {
  const d = temp(t);
  const big = Buffer.alloc(400 * 1024, 7), almost = Buffer.from(big);
  almost[200 * 1024] = 8; // differs only in the middle, where the quick check does not look
  put(d, 'photo.jpg', big); put(d, 'Downloads/other name.jpg', big); put(d, 'photo (1).jpg', big);
  put(d, 'near.jpg', almost);
  put(d, 'x.txt', 'same'); put(d, 'y.txt', 'same'); put(d, 'z.txt', 'diff');
  put(d, 'a.dll', big); put(d, 'e1.txt', ''); put(d, 'e2.txt', '');
  const g = await findDuplicates(await all(d));
  assert.equal(g.length, 2);
  assert.equal(g[0].files[0].name, 'photo.jpg');
  assert.equal(g[0].files.length, 3);
  assert.deepEqual(g[1].files.map((f) => f.name).sort(), ['x.txt', 'y.txt']);
});

test('hard links to one file are not duplicates', async (t) => {
  const d = temp(t);
  fs.linkSync(put(d, 'a.txt', 'hello'), path.join(d, 'b.txt'));
  assert.equal((await findDuplicates(await all(d))).length, 0);
});

test('the last copy can never be deleted', async (t) => {
  const d = temp(t);
  put(d, 'a.txt', 'same'); put(d, 'b.txt', 'same'); put(d, 'c.txt', 'same');
  const [g] = await findDuplicates(await all(d));
  const paths = g.files.map((f) => f.p);
  assert.deepEqual(await verifyDeletion(g, paths), []);
  assert.deepEqual(await verifyDeletion(g, paths.slice(1)), paths.slice(1));
  assert.deepEqual(await verifyDeletion(g, ['/etc/passwd']), []);
  fs.writeFileSync(paths[1], 'changed since');
  assert.deepEqual(await verifyDeletion(g, paths.slice(1)), [paths[2]]);
  fs.rmSync(paths[0]);
  assert.deepEqual(await verifyDeletion(g, paths.slice(1)), []);
});

test('desktop.ini keeps what it had, and clearing restores the old icon', () => {
  const before = '[.ShellClassInfo]\r\nLocalizedResourceName=@shell32.dll,-21770\r\nIconResource=imageres.dll,-112\r\n';
  const one = withIcon(before, { file: 'rufuf-1.ico', id: 'claude', color: '#d97757' });
  assert.match(one, /LocalizedResourceName=@shell32/);
  assert.match(one, /IconResource=rufuf-1\.ico,0/);
  const two = withIcon(one, { file: 'rufuf-2.ico', id: 'discord', color: '#5865f2' });
  assert.doesNotMatch(two, /rufuf-1/);
  assert.equal(withoutIcon(two), before);
  assert.equal(withoutIcon(withIcon('', { file: 'rufuf-1.ico', id: 'x', color: '#000000' })), '');
});

test('a folder icon is written, read, replaced and cleared', async (t) => {
  const d = temp(t);
  const images = (n) => [{ size: 256, png: Buffer.alloc(9, n) }, { size: 16, png: Buffer.alloc(5, n) }];
  await setFolderIcon(d, { id: 'claude', color: '#d97757', images: images(1) });
  await setFolderIcon(d, { id: 'discord', color: '#5865f2', images: images(2) });
  assert.deepEqual(await readFolderIcon(d), { id: 'discord', color: '#5865f2' });
  assert.equal(fs.readdirSync(d).length, 2);
  assert.equal((await listDir(path.dirname(d))).find((e) => e.p === d).icon.id, 'discord');
  await clearFolderIcon(d);
  assert.deepEqual(fs.readdirSync(d), []);
});

test('ico layout', () => {
  const b = makeIco([{ size: 256, png: Buffer.from('abc') }, { size: 16, png: Buffer.from('de') }]);
  assert.equal(b.readUInt16LE(4), 2);
  assert.equal(b[6], 0);
  assert.equal(b.subarray(b.readUInt32LE(18)).toString(), 'abcde');
});

test('icons are suggested from folder names', async () => {
  const { suggest, search } = await import('../ui/icons.js');
  const icons = JSON.parse(fs.readFileSync(path.join(__dirname, '../ui/icons.json'), 'utf8'));
  const id = (n) => suggest(n, icons)?.id;
  assert.equal(id('ملفات كلود'), 'claude');
  assert.equal(id('Claude-Projects'), 'claude');
  assert.equal(id('شات جي بي تي'), 'openai');
  assert.equal(id('ملفات الديسكورد'), 'discord');
  assert.equal(id('Revit2024'), 'autodeskrevit');
  assert.equal(id('الفواتير'), 'receipt');
  assert.equal(id('صور العائلة'), 'users');
  assert.equal(id('zzz'), undefined);
  assert.ok(search('ديسك', icons).some((i) => i.id === 'discord'));
});

test('text is taken from documents and searched whatever the spelling', async (t) => {
  const { extractText, find } = require('../lib/text');
  const { zipSync, strToU8 } = require('fflate');
  const d = temp(t);
  const zip = (parts) => Buffer.from(zipSync(Object.fromEntries(Object.entries(parts).map(([k, v]) => [k, strToU8(v)]))));
  const docx = put(d, 'a.docx', zip({ 'word/document.xml': '<w:p><w:r><w:t>عقد </w:t></w:r><w:r><w:t>الإيجار &amp; الصيانة</w:t></w:r></w:p><w:p><w:t>ثانيًا</w:t></w:p>' }));
  assert.equal(await extractText(docx), 'عقد الإيجار & الصيانة\nثانيًا\n');
  const xlsx = put(d, 'b.xlsx', zip({
    'xl/sharedStrings.xml': '<sst><si><t>البند</t></si><si><t>أسمنت</t></si></sst>',
    'xl/worksheets/sheet1.xml': '<row r="1"><c r="A1" t="s"><v>0</v></c></row><row r="2"><c r="A2" t="s"><v>1</v></c><c r="B2"><v>450</v></c></row>',
  }));
  assert.equal(await extractText(xlsx), 'البند\nأسمنت\t450');
  assert.equal(await extractText(put(d, 'c.txt', Buffer.from([0xe3, 0xd1, 0xcd, 0xc8, 0xc7]))), 'مرحبا');
  assert.equal(find('نسخة من عقد الإيجار النهائي', 'الايجار').hit, 'الإيجار');
  assert.equal(find('المدرسة', 'مدرسه').hit, 'مدرسة');
  assert.equal(find('abc', 'xyz'), null);
});

test('text is taken from a PDF', async (t) => {
  const { extractText } = require('../lib/text');
  assert.match(await extractText(path.join(__dirname, 'fixtures/example.pdf')), /Concrete quantities/);
});

test('sizes add up through the folders, and follow a deletion', async (t) => {
  const { Usage } = require('../lib/usage');
  const d = temp(t);
  put(d, 'a/1.bin', Buffer.alloc(1000)); put(d, 'a/b/2.bin', Buffer.alloc(3000)); put(d, 'c.bin', Buffer.alloc(500));
  put(d, 'Windows/x.dll', Buffer.alloc(100));
  const u = new Usage(d);
  const s = await u.measure();
  assert.equal(s.total, 4600);
  assert.equal(s.big[0].name, '2.bin');
  assert.equal(s.big.find((f) => f.name === 'x.dll').system, true);
  assert.deepEqual((await u.children(d)).items.map((i) => [i.name, i.size]), [['a', 4000], ['c.bin', 500], ['Windows', 100]]);
  u.remove(path.join(d, 'a', 'b'), 3000);
  assert.equal(u.summary().total, 1600);
  assert.equal(u.dirs.get(path.join(d, 'a')), 1000);
});

test('downloads are tidied without replacing anything, and put back', async (t) => {
  const { plan, tidy, undo } = require('../lib/tidy');
  const d = temp(t);
  put(d, 'photo.jpg', 'new'); put(d, 'صور/photo.jpg', 'old'); put(d, 'a.pdf', 'x'); put(d, 'setup.exe', 'x');
  put(d, 'odd.xyz', 'x'); put(d, 'film.mp4', 'x'); put(d, 'film.mp4.crdownload', 'x'); put(d, 'empty.pdf', '');
  assert.deepEqual(await plan(d), { moves: [], pending: true }); // all just arrived
  assert.equal((await plan(d, { since: Date.now() + 1000 })).moves.length, 0);
  const { moves } = await plan(d, { quiet: 0 });
  assert.deepEqual(moves.map((m) => m.name).sort(), ['a.pdf', 'photo.jpg', 'setup.exe']);
  const { done } = await tidy(d, moves);
  assert.equal(fs.readFileSync(path.join(d, 'صور/photo.jpg'), 'utf8'), 'old');
  assert.equal(fs.readFileSync(path.join(d, 'صور/photo (2).jpg'), 'utf8'), 'new');
  assert.deepEqual((await undo(done)).failed, []);
  assert.equal(fs.readFileSync(path.join(d, 'photo.jpg'), 'utf8'), 'new');
  assert.ok(!fs.existsSync(path.join(d, 'PDF')) && fs.existsSync(path.join(d, 'صور/photo.jpg')));
});

test('of equal pictures the HEIC stays, otherwise the one with more pixels', () => {
  const { bestFirst } = require('../lib/similar');
  const f = (name, w, h, size) => ({ name, p: name, w, h, size });
  assert.equal(bestFirst([f('a.jpg', 4000, 3000, 4e6), f('a.heic', 4000, 3000, 2e6)])[0].name, 'a.heic');
  assert.equal(bestFirst([f('a.heic', 1000, 750, 2e6), f('a.jpg', 4000, 3000, 4e6)])[0].name, 'a.jpg');
});

test('a JPG made from HEIC keeps the date and the colour profile', () => {
  const { readHeicMeta, addToJpeg } = require('../lib/heicmeta');
  const m = readHeicMeta(fs.readFileSync(path.join(__dirname, 'fixtures/exif.heic')));
  assert.ok(m.tiff.includes('2024:05:01 10:20:30') && m.tiff.includes('TestCam'));
  assert.equal(m.icc.toString('latin1', 36, 40), 'acsp');
  const j = addToJpeg(Buffer.from([0xff, 0xd8, 0xff, 0xd9]), m);
  assert.equal(j.toString('latin1', 6, 10), 'Exif');
  assert.deepEqual(readHeicMeta(Buffer.from('not a heic')), { tiff: null, icc: null });
});
