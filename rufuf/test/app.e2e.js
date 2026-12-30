'use strict';
// Drives the real program. RUFUF_EXE tests the built .exe instead of the sources.
// SHOTS=<folder> keeps screenshots.
const { _electron } = require('playwright-core');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { execFileSync, spawn } = require('node:child_process');

const win = process.platform === 'win32';
const root = fs.mkdtempSync(path.join(fs.realpathSync.native(os.tmpdir()), 'rufuf-e2e-'));
const files = path.join(root, 'ملفاتي'), data = path.join(root, 'data');
const put = (name, content) => { const p = path.join(files, name); fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, content); return p; };
const heic = fs.readFileSync(path.join(__dirname, 'fixtures/example.heic'));
const png = fs.readFileSync(path.join(__dirname, '../build/icon.png'));

const photo = put('الصور/IMG_2041.HEIC', heic);
put('الصور/شعار.png', png);
put('الصور/تالفة.heic', 'not a picture');
const copy = put('التنزيلات/IMG_2041 (1).HEIC', heic);
for (const n of ['تقرير المشروع.docx', 'ملاحظات.txt', 'سيرة ذاتية.docx', 'عقد إيجار.pdf', 'فاتورة يناير.pdf', 'ميزانية.xlsx', 'عرض.pptx', 'مخطط.dwg']) put(`المستندات/${n}`, n);
for (const n of ['ملفات كلود', 'شات جي بي تي', 'الديسكورد', 'مشاريع Revit', 'AutoCAD 2024', 'فوتوشوب', 'صور العائلة', 'الفواتير', 'جامعة', 'أشياء']) put(`${n}/ملف.txt`, n);
put('أعمال/2024/يناير/موقع/عمق.heic', heic.subarray(0)); // three folders down; the same photo again
put('أعمال/2024/مرسلة.jpg', fs.readFileSync(path.join(__dirname, 'fixtures/same.jpg')));
put('أعمال/كميات.pdf', fs.readFileSync(path.join(__dirname, 'fixtures/example.pdf')));
put('أعمال/مذكرة.txt', 'اجتماع بخصوص الأساسات يوم الأحد');
const downloads = path.join(root, 'downloads');
fs.mkdirSync(downloads);
fs.writeFileSync(path.join(downloads, 'كشف.pdf'), 'x');
fs.mkdirSync(data);
fs.writeFileSync(path.join(data, 'settings.json'), JSON.stringify({ home: [files], tidy: { dir: downloads } }));

const env = { ...process.env, RUFUF_DATA: data, XDG_DATA_HOME: path.join(root, 'xdg') };
const exe = process.env.RUFUF_EXE;
const command = (...args) => (exe ? [exe, args] : [require('electron'), [path.join(__dirname, '..'), ...(win ? [] : ['--no-sandbox']), ...args]]);
const launch = (...args) => { const [executablePath, a] = command(...args); return _electron.launch({ executablePath, args: a, env }); };

let current; // for the report when a step fails
(async () => {
  let app = await launch();
  let page = current = await app.firstWindow();
  // The size of a small laptop screen, so what is below the fold is the same everywhere.
  await app.evaluate(({ BrowserWindow }) => BrowserWindow.getAllWindows()[0].setSize(1000, 700));
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  page.on('console', (m) => { if (m.type() === 'error') console.log('console:', m.text()); });
  page.setDefaultTimeout(20000);
  const shot = async (n) => { if (process.env.SHOTS) { await page.waitForTimeout(500); await page.screenshot({ path: path.join(process.env.SHOTS, `${n}.png`) }); } };
  const item = (name) => page.locator('.item', { hasText: name }).first();
  const nav = (name) => page.locator('#nav').getByRole('button', { name: new RegExp(`^${name}[\\s\\d]*$`) }).click();
  const step = (t) => console.log('ok', t);

  // The home shelves, each type by itself.
  await page.waitForFunction(() => document.querySelectorAll('.shelf-head').length >= 4);
  const heads = await page.locator('.shelf-head h3').allTextContents();
  assert.deepEqual(heads.slice(0, 4), ['المجلدات', 'الصور', 'وورد ونصوص', 'PDF']);
  await page.waitForFunction(() => /صور6وورد ونصوص14PDF3/.test(document.querySelector('#nav').textContent));
  step('home groups by type, with every file counted');

  await shot('home');
  // HEIC thumbnail, then the picture itself.
  await nav('الصور');
  const thumb = item('IMG_2041.HEIC').locator('img');
  await thumb.waitFor();
  await page.waitForFunction(() => [...document.querySelectorAll('.item')].some((i) => i.textContent.includes('IMG_2041') && i.querySelector('img')?.naturalWidth > 0), null, { timeout: 15000 });
  await item('IMG_2041.HEIC').dblclick();
  await page.waitForFunction(() => document.querySelector('#viewer .stage img')?.naturalWidth > 1000, null, { timeout: 15000 });
  step('HEIC opens');
  await shot('viewer');
  await page.keyboard.press('Escape');
  await item('تالفة.heic').dblclick();
  await page.getByText('تعذّر فتح هذه الصورة').waitFor({ timeout: 15000 });
  await page.keyboard.press('Escape');
  step('a broken picture says so');

  await page.locator('#nav').getByRole('button', { name: /^المجلدات/ }).click();
  // Suggested folder icons, written so that Windows shows them.
  await page.getByRole('button', { name: 'اقترح أيقونات للمجلدات' }).click();
  await page.locator('.pick').first().waitFor();
  await shot('suggest');
  await page.getByRole('button', { name: 'تطبيق' }).click();
  await page.getByText('تغيّرت الأيقونة').waitFor({ timeout: 15000 });
  const claude = path.join(files, 'ملفات كلود');
  assert.match(fs.readFileSync(path.join(claude, 'desktop.ini'), 'latin1'), /Icon=claude/);
  if (win) {
    assert.match(execFileSync('attrib', [path.join(claude, 'desktop.ini')]).toString(), /^A?\s*S\s*H/);
    assert.match(execFileSync('attrib', ['/D', claude]).toString(), /^[A\s]*R/);
  }
  await shot('icons');
  step('suggested icons');
  await item('ملفات كلود').click();
  await page.getByRole('button', { name: 'تغيير الأيقونة' }).click();
  await shot('library');
  await page.getByRole('button', { name: 'Discord' }).click();
  await page.getByRole('button', { name: 'تطبيق' }).click();
  await page.waitForFunction(() => document.querySelector('#toast').textContent.includes('تغيّرت الأيقونة'));
  assert.match(fs.readFileSync(path.join(claude, 'desktop.ini'), 'latin1'), /Icon=discord/);
  assert.equal(fs.readdirSync(claude).filter((f) => f.endsWith('.ico')).length, 1);
  step('icon replaced');
  await item('ملفات كلود').click();
  await page.getByRole('button', { name: 'تغيير الأيقونة' }).click();
  await page.getByRole('button', { name: 'إرجاع الأصلية' }).click();
  await page.waitForFunction(() => document.querySelector('#toast').textContent.includes('تغيّرت الأيقونة'));
  assert.deepEqual(fs.readdirSync(claude), ['ملف.txt']);
  step('icon cleared');

  // Duplicates: the copy goes to the bin, the original stays.
  await page.locator('#nav').getByRole('button', { name: 'الملفات المكررة' }).click();
  await page.getByRole('button', { name: 'ابحث في البيت كله' }).click();
  await page.locator('.group').first().waitFor({ timeout: 15000 });
  assert.equal(await page.locator('.group').count(), 1);
  assert.equal(await page.locator('.copy').count(), 3);
  await shot('duplicates');
  await page.locator('.copy input').first().click(); // the only copy left: refused
  assert.equal(await page.locator('.copy.going').count(), 2);
  await page.getByRole('button', { name: /^نقل نسختين/ }).click();
  await shot('confirm');
  await page.locator('dialog').getByRole('button', { name: 'نقل إلى السلة' }).click();
  await page.getByText('لا توجد ملفات مكررة').waitFor({ timeout: 15000 });
  assert.ok(fs.existsSync(photo) && !fs.existsSync(copy));
  step('duplicate went to the bin');

  // A folder shows everything inside it, however deep, by type.
  put('أعمال/2024/يناير/موقع/عمق.heic', heic);
  await nav('ملفاتي');
  await item('أعمال').dblclick();
  await item('عمق.heic').waitFor();
  assert.deepEqual(await page.locator('.shelf-head h3').allTextContents(), ['المجلدات', 'الصور', 'وورد ونصوص', 'PDF']);
  await shot('inside');
  step('a folder shows what its inner folders hold');

  // Previews without opening another program.
  await item('كميات.pdf').click();
  await page.keyboard.press('Space');
  await page.waitForFunction(() => {
    const c = document.querySelector('.pages canvas');
    return c?.width > 300 && c.getContext('2d').getImageData(0, 0, c.width, c.height).data.some((v, i) => i % 4 === 0 && v < 90);
  });
  await shot('pdf');
  await page.keyboard.press('Escape');
  await item('مذكرة.txt').click();
  await page.keyboard.press('Space');
  await page.locator('.reader', { hasText: 'الأساسات' }).waitFor();
  await page.keyboard.press('Escape');
  step('PDF and text previews');

  // Words inside files, in any spelling; and in a PDF.
  for (const [word, name] of [['الاساسات', 'مذكرة.txt'], ['concrete', 'كميات.pdf']]) {
    await nav('البيت');
    await page.locator('#search').fill(word);
    await page.keyboard.press('Enter');
    await page.locator('.hit', { hasText: name }).waitFor();
    await page.getByText('الملفات التي وجدتها في البيت: 1').waitFor();
  }
  await shot('search');
  step('search inside files');

  // HEIC and a smaller JPG of the same photo.
  await nav('الصور المتشابهة');
  await page.getByRole('button', { name: 'ابحث في البيت كله' }).click();
  await page.locator('.photos').first().waitFor({ timeout: 60000 });
  assert.equal(await page.locator('.photos').count(), 1);
  assert.equal(await page.locator('.photo.going').count(), 0);
  await page.getByRole('button', { name: 'أبقِ الأفضل في كل مجموعة' }).click();
  assert.match(await page.locator('.photo.going').allTextContents().then((t) => t.join()), /مرسلة\.jpg/);
  assert.doesNotMatch(await page.locator('.photo:not(.going)').textContent(), /jpg/);
  await shot('similar');
  step('similar pictures');

  // HEIC to JPG.
  await nav('الصور');
  await item('IMG_2041.HEIC').click();
  await page.getByRole('button', { name: 'تحويل إلى JPG' }).click();
  await page.getByText('حُفظت: IMG_2041.jpg').waitFor();
  const jpg = photo.replace('.HEIC', '.jpg');
  assert.ok(fs.statSync(jpg).size > 50000 && Math.abs(fs.statSync(jpg).mtimeMs - fs.statSync(photo).mtimeMs) < 2000);
  step('HEIC to JPG');

  // What fills the disk.
  await nav('ما يملأ القرص');
  await app.evaluate(({ dialog }, dir) => { dialog.showOpenDialog = async () => ({ filePaths: [dir] }); }, files);
  await page.getByRole('button', { name: 'اختر مجلدًا' }).click();
  await page.locator('.use').first().waitFor();
  await shot('usage');
  await page.locator('.use .what', { hasText: 'أعمال' }).click();
  await page.locator('.use', { hasText: '2024' }).waitFor();
  await page.getByRole('button', { name: 'أكبر الملفات' }).click();
  assert.match(await page.locator('.use').first().textContent(), /IMG_2041|عمق/);
  step('disk usage');

  // Downloads: by hand, back again, then by itself.
  await nav('ترتيب التنزيلات…');
  await shot('tidy');
  await page.getByRole('button', { name: 'رتّب الآن' }).click();
  await page.getByText('انتهى ترتيب ملف واحد').waitFor();
  assert.ok(fs.existsSync(path.join(downloads, 'PDF', 'كشف.pdf')));
  await nav('ترتيب التنزيلات…');
  await page.getByRole('button', { name: 'تراجع عن آخر ترتيب' }).click();
  await page.getByText('عادت الملفات إلى أماكنها').waitFor();
  assert.ok(fs.existsSync(path.join(downloads, 'كشف.pdf')));
  await nav('ترتيب التنزيلات…');
  await page.locator('.auto input').check();
  await page.locator('dialog').getByRole('button', { name: 'إغلاق' }).click();
  fs.writeFileSync(path.join(downloads, 'جديد.png'), png);
  await page.getByText('انتهى ترتيب ملف واحد في التنزيلات').waitFor({ timeout: 40000 });
  assert.ok(fs.existsSync(path.join(downloads, 'صور', 'جديد.png')) && fs.existsSync(path.join(downloads, 'كشف.pdf')));
  await nav('ترتيب التنزيلات…');
  await page.locator('.auto input').uncheck();
  await page.locator('dialog').getByRole('button', { name: 'إغلاق' }).click();
  step('downloads tidied, undone, and tidied automatically');

  // Opening a photo from Windows while the program is running.
  const [cmd, args] = command(photo);
  spawn(cmd, args, { env, stdio: 'ignore' });
  await page.waitForFunction(() => document.querySelector('#viewer .stage img')?.naturalWidth > 1000, null, { timeout: 15000 });
  step('second launch opens the photo in the same window');
  assert.deepEqual(errors, []);
  await app.close();

  // ... and when it is not.
  app = await launch(photo);
  page = await app.firstWindow();
  await page.waitForFunction(() => document.querySelector('#viewer .stage img')?.naturalWidth > 1000, null, { timeout: 15000 });
  await app.close();
  step('cold start with a photo');
  fs.rmSync(root, { recursive: true, force: true });
})().catch(async (e) => { console.error(e); if (current && process.env.SHOTS) await current.screenshot({ path: path.join(process.env.SHOTS, "failed.png") }).catch(() => {}); if (current) console.error(await current.evaluate(() => document.body.innerText).catch(() => '')); process.exit(1); });
