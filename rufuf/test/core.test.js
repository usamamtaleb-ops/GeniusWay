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
