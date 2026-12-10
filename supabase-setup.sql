-- LYNEX HR live-sync setup (already applied to the 'Lynex HR' Supabase project).
-- Only needed again if you move the app to a different Supabase project.

create table if not exists public.lynex_records (
  workspace   text             not null,
  collection  text             not null,
  record_id   text             not null,
  data        jsonb            not null,
  sort_key    double precision not null default 0,
  updated_at  timestamptz      not null default now(),
  primary key (workspace, collection, record_id)
);

create or replace function public.lynex_touch() returns trigger
language plpgsql
set search_path = ''
as $$
begin new.updated_at = now(); return new; end;
$$;

drop trigger if exists lynex_touch_trg on public.lynex_records;
create trigger lynex_touch_trg before update on public.lynex_records
  for each row execute function public.lynex_touch();

-- Row Level Security: the app uses the public "anon" key and never deletes records.
alter table public.lynex_records enable row level security;

drop policy if exists "lynex read"   on public.lynex_records;
drop policy if exists "lynex insert" on public.lynex_records;
drop policy if exists "lynex update" on public.lynex_records;
create policy "lynex read"   on public.lynex_records for select to anon using (true);
create policy "lynex insert" on public.lynex_records for insert to anon with check (true);
create policy "lynex update" on public.lynex_records for update to anon using (true) with check (true);

-- New Supabase projects don't auto-grant table access: allow read/insert/update only (no delete)
grant usage on schema public to anon;
grant select, insert, update on public.lynex_records to anon;

-- Turn on real-time push for this table
alter publication supabase_realtime add table public.lynex_records;
