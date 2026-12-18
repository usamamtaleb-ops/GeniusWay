/* مكتبة المختار — طبقة الاتصال بالخادم
 * تقدّم للتطبيق نفس الواجهة التي يقدّمها Claude (db, user, assets, downloads)،
 * فتعمل الصفحة نفسها في ثلاثة أماكن:
 *  - داخل Claude: لا يُستعمل هذا الملف.
 *  - وضع Supabase: حين تُملأ القيم في config.js.
 *  - الوضع التجريبي: بدون خادم، البيانات محفوظة في هذا الجهاز فقط.
 */
(function () {
  'use strict';
  const cfg = window.MUKHTAR_CONFIG || {};
  const live = !!(cfg.supabaseUrl && cfg.supabaseAnonKey && window.supabase);
  const MODE = live ? 'live' : 'demo';

  const parentOf = p => p.replace(/\/[^/]+$/, '');
  const rid = () => (crypto.randomUUID ? crypto.randomUUID() : Date.now().toString(36) + Math.random().toString(36).slice(2)).replace(/-/g, '').slice(0, 20);
  const clone = v => JSON.parse(JSON.stringify(v ?? null));
  const docSnap = (path, data) => ({ id: path.split('/').pop(), exists: data != null, data: () => clone(data), metadata: { fromCache: false } });
  const colSnap = rows => { const docs = rows.map(r => docSnap(r.path, r.data)); return { docs, size: docs.length, empty: !docs.length, metadata: { fromCache: false } }; };

  /* ---------- مخزن البيانات ---------- */
  let store; // {get(path), list(parent), set(path,data), del(path), onChange(cb)}

  if (MODE === 'demo') {
    const KEY = 'mukhtar_demo_db';
    let mem;
    try { mem = JSON.parse(localStorage.getItem(KEY)); } catch (e) {}
    if (!mem) {
      mem = {};
      (window.MUKHTAR_SEED?.books || []).forEach(b => { const { id, ...d } = b; mem['books/' + id] = d; });
      if (window.MUKHTAR_SEED?.settings) mem['settings/store'] = window.MUKHTAR_SEED.settings;
    }
    const subs = new Set();
    const save = () => { try { localStorage.setItem(KEY, JSON.stringify(mem)); } catch (e) { throw new Error('مساحة التخزين في هذا الجهاز ممتلئة'); } };
    const fire = () => setTimeout(() => subs.forEach(f => f()));
    save();
    addEventListener('storage', e => { if (e.key === KEY) { try { mem = JSON.parse(e.newValue) || {}; } catch (x) {} fire(); } });
    store = {
      async get(p) { return mem[p] ?? null; },
      async list(parent) { return Object.keys(mem).filter(k => parentOf(k) === parent && k.split('/').length === parent.split('/').length + 1).map(k => ({ path: k, data: mem[k] })); },
      async set(p, d) { mem[p] = clone(d); save(); fire(); },
      async del(p) { delete mem[p]; save(); fire(); },
      onChange(f) { subs.add(f); return () => subs.delete(f); }
    };
  } else {
    const sb = window.supabase.createClient(cfg.supabaseUrl, cfg.supabaseAnonKey, { auth: { persistSession: true, autoRefreshToken: true } });
    window.MUKHTAR_SB = sb;
    const subs = new Set();
    let t;
    const fire = () => { clearTimeout(t); t = setTimeout(() => subs.forEach(f => f()), 150); };
    sb.channel('docs-changes').on('postgres_changes', { event: '*', schema: 'public', table: 'docs' }, fire).subscribe();
    setInterval(fire, 60000); // احتياط إن انقطع الاتصال اللحظي
    const chk = r => { if (r.error) throw r.error; return r.data; };
    store = {
      async get(p) { const d = chk(await sb.from('docs').select('data').eq('path', p).maybeSingle()); return d ? d.data : null; },
      async list(parent) { return chk(await sb.from('docs').select('path,data').eq('parent', parent)); },
      async set(p, d) { chk(await sb.from('docs').upsert({ path: p, data: d, updated_at: new Date().toISOString() })); fire(); },
      async del(p) { chk(await sb.from('docs').delete().eq('path', p)); fire(); },
      onChange(f) { subs.add(f); return () => subs.delete(f); },
      sb
    };
  }

  /* ---------- واجهة db المتوافقة ---------- */
  function doc(path) {
    return {
      id: path.split('/').pop(), path,
      get: async () => docSnap(path, await store.get(path)),
      set: d => store.set(path, d),
      update: async d => { const cur = await store.get(path); if (cur == null) throw new Error('غير موجود'); return store.set(path, { ...cur, ...d }); },
      delete: () => store.del(path),
      onSnapshot(next, err) {
        let live = true;
        const run = () => store.get(path).then(d => live && next(docSnap(path, d)), e => live && err && err(e));
        run(); const off = store.onChange(run);
        return () => { live = false; off(); };
      }
    };
  }
  function collection(c) {
    return {
      path: c,
      doc: id => doc(c + '/' + (id || rid())),
      onSnapshot(next, err) {
        let live = true;
        const run = () => store.list(c).then(r => live && next(colSnap(r)), e => live && err && err(e));
        run(); const off = store.onChange(run);
        return () => { live = false; off(); };
      }
    };
  }
  const db = { doc, collection };

  /* ---------- المستخدم ---------- */
  let uidP;
  const user = {
    id() {
      if (uidP) return uidP;
      if (MODE === 'demo') {
        let id = localStorage.getItem('mukhtar_demo_uid');
        if (!id) { id = 'demo-' + rid(); localStorage.setItem('mukhtar_demo_uid', id); }
        return (uidP = Promise.resolve(id));
      }
      return (uidP = (async () => {
        const sb = store.sb;
        let { data } = await sb.auth.getSession();
        if (!data.session) {
          const r = await sb.auth.signInAnonymously();
          if (r.error) { console.warn('فعّل الدخول المجهول في Supabase', r.error); return null; }
          data = r.data;
        }
        return data.session?.user?.id || data.user?.id || null;
      })());
    },
    async canEdit() {
      if (MODE === 'demo') return true; // في الوضع التجريبي الكل مدير لتجربة اللوحة
      await user.id();
      const { data, error } = await store.sb.rpc('is_admin');
      return !error && data === true;
    }
  };

  /* ---------- الملفات (الأغلفة وملفات PDF) ---------- */
  const isPdf = f => /pdf/i.test(f.type) || /\.pdf$/i.test(f.name || '');
  const assets = {
    async upload(file) {
      const ext = (file.name || '').split('.').pop().toLowerCase().replace(/[^a-z0-9]/g, '').slice(0, 5) || 'bin';
      const id = (isPdf(file) ? 'e_' : 'c_') + rid() + '.' + ext;
      if (MODE === 'demo') {
        if (file.size > 2.5e6) throw new Error('في الوضع التجريبي الحد 2.5 ميغابايت للملف');
        const url = await new Promise((ok, no) => { const r = new FileReader(); r.onload = () => ok(r.result); r.onerror = no; r.readAsDataURL(file); });
        localStorage.setItem('mukhtar_asset_' + id, url);
        return { id };
      }
      const bucket = id.startsWith('e_') ? 'ebooks' : 'covers';
      const { error } = await store.sb.storage.from(bucket).upload(id, file, { contentType: file.type || undefined, upsert: false });
      if (error) throw error;
      return { id };
    },
    async delete(id) {
      if (!id) return;
      if (MODE === 'demo') { localStorage.removeItem('mukhtar_asset_' + id); return; }
      await store.sb.storage.from(id.startsWith('e_') ? 'ebooks' : 'covers').remove([id]);
    }
  };
  /* رابط عرض ملف: الأغلفة مباشرة، وملفات الكتب برابط مؤقت عند الضغط */
  function url(id) {
    if (!id) return '';
    if (MODE === 'demo') return localStorage.getItem('mukhtar_asset_' + id) || '';
    if (id.startsWith('e_')) return '#';
    return store.sb.storage.from('covers').getPublicUrl(id).data.publicUrl;
  }
  async function openFile(id) {
    if (MODE === 'demo') { const u = url(id); if (u) { const a = document.createElement('a'); a.href = u; a.download = 'كتاب.pdf'; a.click(); } return; }
    const { data, error } = await store.sb.storage.from('ebooks').createSignedUrl(id, 600, { download: true });
    if (error) { alert('تعذّر فتح الملف. يتاح التحميل بعد تأكيد الدفع.'); return; }
    window.open(data.signedUrl, '_blank');
  }
  const downloads = {
    async save({ filename, data }) {
      const blob = data instanceof Blob ? data : new Blob(['\ufeff' + data], { type: 'text/csv;charset=utf-8' });
      const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = filename; a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 4000);
    }
  };

  const caps = { db, user, assets, downloads };
  window.MUKHTAR_BACKEND = { use: async n => caps[n] ?? null };
  window.MUKHTAR = { mode: MODE, url, openFile, store };

  /* ---------- روابط تحميل الكتب ---------- */
  document.addEventListener('click', e => {
    const a = e.target.closest('a[data-dl]');
    if (!a) return;
    e.preventDefault();
    openFile(a.dataset.dl);
  });

  /* ---------- دخول الإدارة وشريط الوضع التجريبي ---------- */
  function ui() {
    const st = document.createElement('style');
    st.textContent = '.mkbar{background:#d9bf8a;color:#1f2a6b;text-align:center;font-size:14px;padding:6px 12px;font-weight:700}.mkbar button{background:none;border:0;text-decoration:underline;color:inherit;font:inherit;cursor:pointer}#mkLogin .db label{display:block;margin-bottom:12px}#mkLogin input{width:100%;height:46px;border-radius:12px;border:1.5px solid var(--line);padding:0 14px;background:var(--bg)}';
    document.head.appendChild(st);
    if (MODE === 'demo') {
      const bar = document.createElement('div');
      bar.className = 'mkbar';
      bar.innerHTML = 'وضع تجريبي: البيانات محفوظة في هذا الجهاز فقط، ولوحة الإدارة مفتوحة للتجربة. <button type="button" id="mkReset">إعادة البيانات الأصلية</button>';
      document.body.prepend(bar);
      bar.querySelector('#mkReset').onclick = () => { if (confirm('تُحذف كل التغييرات والطلبات التجريبية. متابعة؟')) { Object.keys(localStorage).filter(k => k.startsWith('mukhtar_')).forEach(k => localStorage.removeItem(k)); location.reload(); } };
      return;
    }
    const links = document.querySelector('footer .lnk')?.parentElement;
    const btn = document.createElement('button');
    btn.className = 'lnk'; btn.type = 'button';
    links && links.appendChild(btn);
    const sb = store.sb;
    const refresh = async () => {
      const { data } = await sb.auth.getSession();
      const signed = data.session && !data.session.user.is_anonymous;
      btn.textContent = signed ? 'خروج من حساب الإدارة' : 'دخول الإدارة';
      btn.onclick = signed ? async () => { await sb.auth.signOut(); location.hash = ''; location.reload(); } : openLogin;
    };
    refresh();
    function openLogin() {
      let d = document.getElementById('mkLogin');
      if (!d) { d = document.createElement('dialog'); d.id = 'mkLogin'; document.body.appendChild(d); d.addEventListener('click', e => { if (e.target === d) d.close(); }); }
      d.innerHTML = '<form method="dialog" id="mkF"><div class="dh"><h2>دخول الإدارة</h2><button class="x" type="button" data-close aria-label="إغلاق">×</button></div><div class="db"><label>البريد الإلكتروني<input id="mkE" type="email" required autocomplete="username"></label><label>كلمة المرور<input id="mkP" type="password" required autocomplete="current-password"></label><p class="note" id="mkErr" style="color:var(--red)"></p></div><div class="df"><span></span><button class="btn" type="submit" id="mkGo">دخول</button></div></form>';
      d.querySelector('#mkF').onsubmit = async ev => {
        ev.preventDefault();
        const go = d.querySelector('#mkGo'); go.disabled = true; go.textContent = 'جارٍ الدخول…';
        const { error } = await sb.auth.signInWithPassword({ email: d.querySelector('#mkE').value.trim(), password: d.querySelector('#mkP').value });
        if (error) { d.querySelector('#mkErr').textContent = 'البريد أو كلمة المرور غير صحيحة.'; go.disabled = false; go.textContent = 'دخول'; return; }
        location.hash = 'admin'; location.reload();
      };
      d.showModal();
    }
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', ui); else ui();
})();
