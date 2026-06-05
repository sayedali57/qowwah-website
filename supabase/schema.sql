-- ============================================================
--  QOWWAH | قوة  —  Supabase schema
--  Safe to run in the SAME project as becuriouskw.com.
--  Everything is prefixed `qowwah_` so it won't touch your other site.
--  Run this in: Supabase Dashboard → SQL Editor → New query → Run.
-- ============================================================

-- ---------- Admin allowlist ----------
-- Only these emails can add / edit / delete. Add more inside the array.
create or replace function public.is_qowwah_admin()
returns boolean
language sql
stable
as $$
  select coalesce(auth.jwt() ->> 'email', '') in (
    'saleh@emergegcc.com'
    -- , 'another-admin@example.com'
  );
$$;

-- ---------- Episodes ----------
create table if not exists public.qowwah_episodes (
  id              uuid primary key default gen_random_uuid(),
  created_at      timestamptz not null default now(),
  episode_number  int,
  title           text not null,
  description     text,
  duration        text,           -- e.g. "52:48"
  published_date  date,
  thumbnail_url   text,
  media_url       text,           -- YouTube / audio link
  published       boolean not null default true,
  sort_order      int not null default 0
);

-- ---------- Articles ----------
create table if not exists public.qowwah_articles (
  id              uuid primary key default gen_random_uuid(),
  created_at      timestamptz not null default now(),
  title           text not null,
  slug            text unique,
  excerpt         text,
  body            text,           -- long form (plain text / markdown)
  cover_url       text,
  published_date  date,
  published       boolean not null default true,
  sort_order      int not null default 0
);

-- ---------- Row Level Security ----------
alter table public.qowwah_episodes enable row level security;
alter table public.qowwah_articles enable row level security;

-- Public can read only published rows
drop policy if exists "qowwah_episodes public read" on public.qowwah_episodes;
create policy "qowwah_episodes public read"
  on public.qowwah_episodes for select
  using (published = true);

drop policy if exists "qowwah_articles public read" on public.qowwah_articles;
create policy "qowwah_articles public read"
  on public.qowwah_articles for select
  using (published = true);

-- Admins can do everything (incl. see unpublished)
drop policy if exists "qowwah_episodes admin all" on public.qowwah_episodes;
create policy "qowwah_episodes admin all"
  on public.qowwah_episodes for all
  using (public.is_qowwah_admin())
  with check (public.is_qowwah_admin());

drop policy if exists "qowwah_articles admin all" on public.qowwah_articles;
create policy "qowwah_articles admin all"
  on public.qowwah_articles for all
  using (public.is_qowwah_admin())
  with check (public.is_qowwah_admin());

-- ---------- Storage bucket for images ----------
insert into storage.buckets (id, name, public)
values ('qowwah-media', 'qowwah-media', true)
on conflict (id) do nothing;

-- Anyone can view images
drop policy if exists "qowwah media public read" on storage.objects;
create policy "qowwah media public read"
  on storage.objects for select
  using (bucket_id = 'qowwah-media');

-- Only admins can upload / change / delete images
drop policy if exists "qowwah media admin write" on storage.objects;
create policy "qowwah media admin write"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'qowwah-media' and public.is_qowwah_admin());

drop policy if exists "qowwah media admin update" on storage.objects;
create policy "qowwah media admin update"
  on storage.objects for update to authenticated
  using (bucket_id = 'qowwah-media' and public.is_qowwah_admin());

drop policy if exists "qowwah media admin delete" on storage.objects;
create policy "qowwah media admin delete"
  on storage.objects for delete to authenticated
  using (bucket_id = 'qowwah-media' and public.is_qowwah_admin());

-- ---------- Optional: seed the 3 sample episodes ----------
insert into public.qowwah_episodes (episode_number, title, description, duration, published_date, thumbnail_url, sort_order)
values
 (13, 'استعادة قلب المسلم', 'كيف تعود للاتصال بالله وتبني حياة متوازنة في زمن الانشغال.', '52:48', '2024-05-12', '/assets/ep1.jpg', 30),
 (21, 'مقدمة إلى ثبات القلب', 'أدوات عملية للتعامل مع التشتت والقلق في حياتك اليومية.', '47:16', '2024-04-28', '/assets/ep2.jpg', 20),
 (19, 'العمل عبادة وعمارة', 'فهم أعمق للنية والإتقان والأثر في مجال عملك.', '1:02:31', '2024-04-14', '/assets/ep3.jpg', 10)
on conflict do nothing;
