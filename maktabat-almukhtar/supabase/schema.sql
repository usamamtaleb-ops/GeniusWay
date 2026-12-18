-- مكتبة المختار الليبية: قاعدة البيانات وقواعد الحماية في Supabase
-- شغّل هذا الملف كاملًا مرة واحدة من: SQL Editor ← New query ← Run
-- ثم شغّل seed.sql لإضافة الكتب الأولية.

-- ========== الجداول ==========
-- كل بيانات المتجر في جدول واحد بمسارات:
--   books/<id>       الكتب
--   settings/store   إعدادات الدفع والتوصيل
--   orders/<uid>     طلبات كل زبون
create table if not exists public.docs (
  path       text primary key,
  parent     text generated always as (regexp_replace(path, '/[^/]+$', '')) stored,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
create index if not exists docs_parent_idx on public.docs (parent);

-- حسابات الإدارة: أضف معرّف المستخدم هنا بعد إنشاء حسابه (انظر الدليل)
create table if not exists public.admins (
  uid uuid primary key references auth.users (id) on delete cascade
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where uid = auth.uid())
$$;
grant execute on function public.is_admin() to anon, authenticated;

-- ========== قواعد القراءة والكتابة ==========
alter table public.docs   enable row level security;
alter table public.admins enable row level security;

drop policy if exists admins_self on public.admins;
create policy admins_self on public.admins for select using (uid = auth.uid());

drop policy if exists docs_read on public.docs;
create policy docs_read on public.docs for select using (
  parent in ('books', 'settings')                -- الكتب والإعدادات للجميع
  or path = 'orders/' || auth.uid()::text        -- الزبون يرى طلباته فقط
  or public.is_admin()                           -- المدير يرى كل شيء
);

drop policy if exists docs_admin_all on public.docs;
create policy docs_admin_all on public.docs for all
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists docs_own_order_insert on public.docs;
create policy docs_own_order_insert on public.docs for insert
  with check (path = 'orders/' || auth.uid()::text);

drop policy if exists docs_own_order_update on public.docs;
create policy docs_own_order_update on public.docs for update
  using (path = 'orders/' || auth.uid()::text)
  with check (path = 'orders/' || auth.uid()::text);

-- ========== حماية الطلبات ==========
-- الزبون يضيف طلبات جديدة فقط بحالة «بانتظار الدفع»،
-- ولا يستطيع تغيير حالة طلب (مثل جعله «مدفوعًا») ولا تعديله ولا حذفه.
create or replace function public.guard_orders()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  o     jsonb;
  old_o jsonb;
begin
  if new.parent <> 'orders' or public.is_admin() then
    return new;
  end if;
  if jsonb_typeof(coalesce(new.data -> 'list', '[]'::jsonb)) <> 'array' then
    raise exception 'صيغة الطلبات غير صحيحة';
  end if;
  if tg_op = 'UPDATE' and jsonb_array_length(coalesce(new.data -> 'list', '[]'::jsonb))
                        < jsonb_array_length(coalesce(old.data -> 'list', '[]'::jsonb)) then
    raise exception 'لا يمكن حذف طلب';
  end if;
  for o in select value from jsonb_array_elements(coalesce(new.data -> 'list', '[]'::jsonb)) loop
    old_o := null;
    if tg_op = 'UPDATE' then
      select x.value into old_o
      from jsonb_array_elements(coalesce(old.data -> 'list', '[]'::jsonb)) x
      where x.value ->> 'no' = o ->> 'no'
      limit 1;
    end if;
    if old_o is null then
      if coalesce(o ->> 'status', 'new') <> 'new' or coalesce((o ->> 'stockDone')::boolean, false) then
        raise exception 'الطلب الجديد يجب أن يكون بانتظار الدفع';
      end if;
    elsif o is distinct from old_o then
      raise exception 'لا يمكن تعديل طلب سابق';
    end if;
  end loop;
  return new;
end
$$;

drop trigger if exists guard_orders on public.docs;
create trigger guard_orders before insert or update on public.docs
  for each row execute function public.guard_orders();

-- ========== التحديث اللحظي ==========
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null;
end $$;

-- ========== الملفات ==========
-- covers: أغلفة الكتب (عامة)
-- ebooks: ملفات PDF (خاصة، لا يحمّلها إلا من دُفع طلبه)
insert into storage.buckets (id, name, public)
values ('covers', 'covers', true), ('ebooks', 'ebooks', false)
on conflict (id) do nothing;

drop policy if exists covers_admin on storage.objects;
create policy covers_admin on storage.objects for all to authenticated
  using (bucket_id = 'covers' and public.is_admin())
  with check (bucket_id = 'covers' and public.is_admin());

drop policy if exists ebooks_admin on storage.objects;
create policy ebooks_admin on storage.objects for all to authenticated
  using (bucket_id = 'ebooks' and public.is_admin())
  with check (bucket_id = 'ebooks' and public.is_admin());

drop policy if exists ebooks_buyer on storage.objects;
create policy ebooks_buyer on storage.objects for select to authenticated
  using (
    bucket_id = 'ebooks' and exists (
      select 1
      from public.docs b
      join public.docs o on o.path = 'orders/' || auth.uid()::text
      cross join lateral jsonb_array_elements(coalesce(o.data -> 'list', '[]'::jsonb)) ord
      cross join lateral jsonb_array_elements(coalesce(ord -> 'items', '[]'::jsonb)) it
      where b.parent = 'books'
        and b.data ->> 'file' = storage.objects.name
        and ord ->> 'status' in ('paid', 'shipped', 'done')
        and it ->> 'f' = 'e'
        and it ->> 'id' = split_part(b.path, '/', 2)
    )
  );
