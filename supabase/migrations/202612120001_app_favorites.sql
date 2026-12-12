-- Ultimate Stream: private watchlist storage.
-- Apply this migration in the Supabase SQL Editor.
create table if not exists public.app_favorites (
  id bigint generated always as identity primary key,
  installation_id text not null,
  item_key text not null,
  item_type text not null check (item_type in ('movie', 'show')),
  rating_key text not null,
  title text not null,
  summary text not null default '',
  year text not null default '',
  poster_url text not null default '',
  created_at timestamptz not null default now(),
  constraint app_favorites_installation_item_unique unique (installation_id, item_key)
);

create index if not exists app_favorites_installation_created_idx
  on public.app_favorites (installation_id, created_at desc);

alter table public.app_favorites enable row level security;
-- Access is intentionally server-only through the Supabase service role.
-- Do not create anon/authenticated policies for this table.
grant usage on schema public to service_role;
grant select, insert, delete on table public.app_favorites to service_role;
grant usage, select on sequence public.app_favorites_id_seq to service_role;
