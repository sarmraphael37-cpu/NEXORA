-- 004: Seller stores and store membership.

create table public.stores (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  slug text not null unique,
  description text,
  logo_url text,
  banner_url text,
  status text not null default 'PENDING'
    check (status in ('PENDING', 'ACTIVE', 'SUSPENDED', 'CLOSED')),
  verification_status text not null default 'UNVERIFIED'
    check (verification_status in ('UNVERIFIED', 'PENDING', 'VERIFIED', 'REJECTED')),
  commission_rate numeric(5,2) not null default 5.00
    check (commission_rate >= 0 and commission_rate <= 100),
  currency text not null default 'XAF',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index stores_owner_id_idx on public.stores (owner_id);
create index stores_status_idx on public.stores (status);
create index stores_slug_idx on public.stores (slug);

alter table public.stores enable row level security;

create table public.store_members (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member'
    check (role in ('owner', 'manager', 'member')),
  created_at timestamptz not null default now(),
  unique (store_id, user_id)
);

create index store_members_store_id_idx on public.store_members (store_id);
create index store_members_user_id_idx on public.store_members (user_id);

alter table public.store_members enable row level security;

-- True if the caller is a member (any role) of the given store.
create or replace function public.is_store_member(store_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.store_members
    where store_id = is_store_member.store_id
      and user_id = auth.uid()
  );
$$;

-- True if the caller owns the given store.
create or replace function public.is_store_owner(store_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.store_members
    where store_id = is_store_owner.store_id
      and user_id = auth.uid()
      and role = 'owner'
  );
$$;

-- A member of a store, by product id. Used by product-scoped policies.
create or replace function public.is_store_member_for_product(product_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.products p
    join public.store_members sm on sm.store_id = p.store_id
    where p.id = product_id
      and sm.user_id = auth.uid()
  );
$$;

-- ── stores policies ────────────────────────────────────────────────────────

-- ACTIVE stores are public; members and admins see everything.
create policy "stores_select_active"
  on public.stores
  for select
  using (status = 'ACTIVE' or public.is_store_member(id) or public.is_admin());

-- A seller may open a store in their own name. It starts in PENDING.
create policy "stores_insert_owner"
  on public.stores
  for insert
  with check (public.is_seller() and owner_id = auth.uid());

create policy "stores_update_owner"
  on public.stores
  for update
  using (public.is_store_owner(id) or public.is_admin())
  with check (public.is_store_owner(id) or public.is_admin());

create policy "stores_delete_admin"
  on public.stores
  for delete
  using (public.is_admin());

-- ── store_members policies ─────────────────────────────────────────────────

-- Users see their own memberships; owners and admins see store members.
create policy "store_members_select_own"
  on public.store_members
  for select
  using (
    user_id = auth.uid()
    or public.is_store_owner(store_id)
    or public.is_admin()
  );

create policy "store_members_insert_owner"
  on public.store_members
  for insert
  with check (public.is_store_owner(store_id) or public.is_admin());

create policy "store_members_update_owner"
  on public.store_members
  for update
  using (public.is_store_owner(store_id) or public.is_admin())
  with check (public.is_store_owner(store_id) or public.is_admin());

create policy "store_members_delete_owner"
  on public.store_members
  for delete
  using (public.is_store_owner(store_id) or public.is_admin());
