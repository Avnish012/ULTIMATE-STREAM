-- Device-scoped profiles, favorites and playback history.
-- These records are accessed only by the Render server using the Supabase service role.
create table if not exists public.app_profiles (
  installation_id text not null,
  profile_key text not null,
  display_name text not null,
  avatar_key text not null default 'person',
  is_default boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (installation_id, profile_key),
  constraint app_profiles_installation_id_format check (installation_id ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'),
  constraint app_profiles_profile_key_format check (profile_key = 'default' or profile_key ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'),
  constraint app_profiles_display_name_length check (char_length(trim(display_name)) between 1 and 32)
);
create unique index if not exists app_profiles_one_default_per_installation
  on public.app_profiles (installation_id) where is_default;
create unique index if not exists app_profiles_unique_name_per_installation
  on public.app_profiles (installation_id, lower(display_name));

create table if not exists public.app_favorites (
  installation_id text not null,
  profile_key text not null default 'default',
  item_key text not null,
  item_type text not null check (item_type in ('movie', 'show')),
  item_id text not null,
  title text not null,
  summary text not null default '',
  year text not null default '',
  poster_url text not null default '',
  created_at timestamptz not null default now(),
  primary key (installation_id, profile_key, item_key),
  constraint app_favorites_installation_id_format check (installation_id ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'),
  constraint app_favorites_profile_key_format check (profile_key = 'default' or profile_key ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'),
  constraint app_favorites_item_id_format check (item_id ~ '^[0-9]{1,20}$')
);
create index if not exists app_favorites_recent_idx
  on public.app_favorites (installation_id, profile_key, created_at desc);

create table if not exists public.app_watch_state (
  installation_id text not null,
  profile_key text not null,
  item_key text not null,
  item_type text not null check (item_type in ('movie', 'show')),
  item_id text not null,
  title text not null,
  summary text not null default '',
  year text not null default '',
  poster_url text not null default '',
  position_ms bigint not null default 0 check (position_ms >= 0),
  duration_ms bigint not null default 0 check (duration_ms >= 0),
  completed boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (installation_id, profile_key, item_key),
  constraint app_watch_state_installation_id_format check (installation_id ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'),
  constraint app_watch_state_profile_key_format check (profile_key = 'default' or profile_key ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'),
  constraint app_watch_state_item_id_format check (item_id ~ '^[0-9]{1,20}$')
);
create index if not exists app_watch_state_recent_idx
  on public.app_watch_state (installation_id, profile_key, updated_at desc);

alter table public.app_profiles enable row level security;
alter table public.app_favorites enable row level security;
alter table public.app_watch_state enable row level security;

revoke all on public.app_profiles from anon, authenticated;
revoke all on public.app_favorites from anon, authenticated;
revoke all on public.app_watch_state from anon, authenticated;
grant select, insert, update, delete on public.app_profiles to service_role;
grant select, insert, update, delete on public.app_favorites to service_role;
grant select, insert, update, delete on public.app_watch_state to service_role;
