-- 005: Catalog taxonomy — categories and brands.

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  description text,
  image_url text,
  parent_id uuid references public.categories(id) on delete set null,
  sort_order int not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index categories_parent_id_idx on public.categories (parent_id);
create index categories_active_sort_idx on public.categories (is_active, sort_order);
create index categories_slug_idx on public.categories (slug);

alter table public.categories enable row level security;

create table public.brands (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  description text,
  logo_url text,
  website_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index brands_slug_idx on public.brands (slug);
create index brands_active_idx on public.brands (is_active);

alter table public.brands enable row level security;

-- ── categories policies ────────────────────────────────────────────────────

-- Active categories are public (navigation/filtering).
create policy "categories_select_active"
  on public.categories
  for select
  using (is_active = true or public.is_admin());

create policy "categories_insert_admin"
  on public.categories
  for insert
  with check (public.is_admin());

create policy "categories_update_admin"
  on public.categories
  for update
  using (public.is_admin())
  with check (public.is_admin());

create policy "categories_delete_admin"
  on public.categories
  for delete
  using (public.is_admin());

-- ── brands policies ────────────────────────────────────────────────────────

create policy "brands_select_active"
  on public.brands
  for select
  using (is_active = true or public.is_admin());

create policy "brands_insert_admin"
  on public.brands
  for insert
  with check (public.is_admin());

create policy "brands_update_admin"
  on public.brands
  for update
  using (public.is_admin())
  with check (public.is_admin());

create policy "brands_delete_admin"
  on public.brands
  for delete
  using (public.is_admin());
