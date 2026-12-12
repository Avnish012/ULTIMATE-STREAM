-- Ultimate Stream Source Hub: installed connector registry and profile preferences.
-- Connector secrets are intentionally not stored in these tables.
create table if not exists public.source_connectors (
  source_id text primary key,
  name text not null check (char_length(name) between 2 and 80),
  version text not null,
  manifest jsonb not null check (jsonb_typeof(manifest) = 'object'),
  status text not null default 'installed'
    check (status in ('installed', 'disabled', 'blocked')),
  installed_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.profile_source_preferences (
  installation_id text not null
    check (installation_id ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'),
  profile_key text not null check (char_length(profile_key) between 1 and 80),
  source_id text not null references public.source_connectors(source_id) on delete cascade,
  enabled boolean not null default true,
  sort_order integer not null default 0 check (sort_order between 0 and 10000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (installation_id, profile_key, source_id)
);

create index if not exists profile_source_preferences_profile_idx
  on public.profile_source_preferences (installation_id, profile_key, enabled, sort_order);

alter table public.source_connectors enable row level security;
alter table public.profile_source_preferences enable row level security;

-- Server-only access. No anon/authenticated policies or client grants.
grant usage on schema public to service_role;
grant select, insert, update, delete on table public.source_connectors to service_role;
grant select, insert, update, delete on table public.profile_source_preferences to service_role;
