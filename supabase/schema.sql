-- Flexible hierarchy for the Cetina Montessori curriculum.
create extension if not exists "pgcrypto";

create table curriculum_levels (
  id uuid primary key default gen_random_uuid(), name text not null, reference_age text,
  purpose text, position integer not null default 0, created_at timestamptz default now()
);
create table curriculum_terms (
  id uuid primary key default gen_random_uuid(), level_id uuid not null references curriculum_levels(id) on delete cascade,
  name text not null, position integer not null default 0
);
create table curriculum_modules (
  id uuid primary key default gen_random_uuid(), term_id uuid not null references curriculum_terms(id) on delete cascade,
  name text not null, description text, position integer not null default 0
);
create table curriculum_weeks (
  id uuid primary key default gen_random_uuid(), module_id uuid not null references curriculum_modules(id) on delete cascade,
  title text not null, summary text, position integer not null default 0,
  content jsonb not null default '{}'::jsonb, updated_at timestamptz default now()
);
create table week_resources (
  id uuid primary key default gen_random_uuid(), week_id uuid not null references curriculum_weeks(id) on delete cascade,
  name text not null, kind text not null check (kind in ('pdf','image','video','audio','document','presentation','worksheet','archive','link')),
  url text not null, position integer not null default 0, created_at timestamptz default now()
);
create table week_versions (
  id uuid primary key default gen_random_uuid(), week_id uuid not null references curriculum_weeks(id) on delete cascade,
  snapshot jsonb not null, created_by uuid references auth.users(id), created_at timestamptz default now()
);
create index on curriculum_terms(level_id, position);
create index on curriculum_modules(term_id, position);
create index on curriculum_weeks(module_id, position);
create index curriculum_week_search on curriculum_weeks using gin (to_tsvector('spanish', coalesce(title,'') || ' ' || coalesce(summary,'') || ' ' || content::text));

-- Enable public reading; restrict all mutation to authenticated administrators in production.
alter table curriculum_levels enable row level security;
alter table curriculum_terms enable row level security;
alter table curriculum_modules enable row level security;
alter table curriculum_weeks enable row level security;
alter table week_resources enable row level security;
alter table week_versions enable row level security;
create policy "public curriculum reading" on curriculum_levels for select using (true);
create policy "public curriculum reading" on curriculum_terms for select using (true);
create policy "public curriculum reading" on curriculum_modules for select using (true);
create policy "public curriculum reading" on curriculum_weeks for select using (true);
create policy "public curriculum reading" on week_resources for select using (true);
