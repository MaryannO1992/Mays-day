-- May's Day sync: run once in the Supabase SQL Editor.
create table if not exists public.mays_day_items (
  user_id    uuid        not null default auth.uid() references auth.users (id) on delete cascade,
  id         text        not null,
  data       jsonb,
  deleted    boolean     not null default false,
  edited     bigint      not null,                 -- when the device made the change (ms)
  updated_at timestamptz not null default now(),   -- when the server received it
  primary key (user_id, id)
);
create index if not exists mays_day_items_changes on public.mays_day_items (user_id, updated_at);

-- Newest edit wins: an older edit arriving late is ignored.
create or replace function public.mays_day_stamp() returns trigger
language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and new.edited < old.edited then return null; end if;
  new.updated_at := clock_timestamp();
  return new;
end $$;
drop trigger if exists mays_day_stamp on public.mays_day_items;
create trigger mays_day_stamp before insert or update on public.mays_day_items
  for each row execute function public.mays_day_stamp();

-- Only a signed-in person can use the table, and only for their own rows.
alter table public.mays_day_items enable row level security;
revoke all on public.mays_day_items from anon, authenticated;
grant select, insert, update on public.mays_day_items to authenticated;
drop policy if exists "read own"   on public.mays_day_items;
drop policy if exists "add own"    on public.mays_day_items;
drop policy if exists "change own" on public.mays_day_items;
create policy "read own"   on public.mays_day_items for select to authenticated using ((select auth.uid()) = user_id);
create policy "add own"    on public.mays_day_items for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "change own" on public.mays_day_items for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
