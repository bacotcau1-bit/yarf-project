-- Jalankan di Supabase SQL Editor.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);
create table if not exists public.economic_events (
  id text primary key,
  event_name text not null,
  currency text not null default 'USD',
  impact text not null default 'Medium' check (impact in ('High','Medium','Low')),
  event_date date not null,
  event_time text not null,
  previous text,
  forecast text,
  actual text,
  description text,
  source_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.ai_analysis (
  id uuid primary key default gen_random_uuid(),
  event_id text references public.economic_events(id) on delete cascade,
  direction text not null default 'NEUTRAL' check (direction in ('BUY','SELL','NEUTRAL')),
  confidence numeric,
  reasons text,
  supporting_factors text,
  opposing_factors text,
  news_explanation text,
  analysis_status text not null default 'PRE-RELEASE',
  updated_at timestamptz not null default now()
);
create table if not exists public.admin_logs (
  id uuid primary key default gen_random_uuid(),
  admin_id uuid references auth.users(id),
  action text not null,
  target_id text,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin'); $$;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$ begin
  insert into public.profiles(id,email,role) values(new.id,new.email,'user')
  on conflict(id) do update set email=excluded.email;
  return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.economic_events enable row level security;
alter table public.ai_analysis enable row level security;
alter table public.admin_logs enable row level security;

drop policy if exists "profile read self or admin" on public.profiles;
create policy "profile read self or admin" on public.profiles for select to authenticated using (id=auth.uid() or public.is_admin());
drop policy if exists "events read authenticated" on public.economic_events;
create policy "events read authenticated" on public.economic_events for select to authenticated using (true);
drop policy if exists "events admin write" on public.economic_events;
create policy "events admin write" on public.economic_events for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "analysis read authenticated" on public.ai_analysis;
create policy "analysis read authenticated" on public.ai_analysis for select to authenticated using (true);
drop policy if exists "analysis admin write" on public.ai_analysis;
create policy "analysis admin write" on public.ai_analysis for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "logs admin read" on public.admin_logs;
create policy "logs admin read" on public.admin_logs for select to authenticated using (public.is_admin());
drop policy if exists "logs admin insert" on public.admin_logs;
create policy "logs admin insert" on public.admin_logs for insert to authenticated with check (public.is_admin());

-- Setelah akun Google admin berhasil login satu kali, ubah role-nya:
-- update public.profiles set role='admin' where email='EMAIL_ADMIN_KAMU';
-- Jangan pernah membuka policy UPDATE role untuk pengguna biasa.

-- Aktifkan Realtime untuk tabel yang perlu dipantau (jika belum termasuk publication):
alter publication supabase_realtime add table public.economic_events;
alter publication supabase_realtime add table public.ai_analysis;
