-- 007: Carts, wishlists, and addresses.

create table public.carts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  session_id text,
  -- coupon_id is added in the coupons migration (008) via ALTER TABLE,
  -- because this table is created before public.coupons exists.
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (user_id is not null or session_id is not null)
);

-- One cart per authenticated user.
create unique index carts_user_id_unique on public.carts (user_id) where user_id is not null;
-- One cart per anonymous session.
create unique index carts_session_id_unique on public.carts (session_id) where session_id is not null;

alter table public.carts enable row level security;

create table public.cart_items (
  id uuid primary key default gen_random_uuid(),
  cart_id uuid not null references public.carts(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  variant_id uuid references public.product_variants(id) on delete cascade,
  quantity int not null default 1 check (quantity > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (cart_id, product_id, variant_id)
);

create index cart_items_cart_id_idx on public.cart_items (cart_id);
create index cart_items_product_id_idx on public.cart_items (product_id);

alter table public.cart_items enable row level security;

create table public.wishlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id)
);

alter table public.wishlists enable row level security;

create table public.wishlist_items (
  id uuid primary key default gen_random_uuid(),
  wishlist_id uuid not null references public.wishlists(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  variant_id uuid references public.product_variants(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (wishlist_id, product_id, variant_id)
);

create index wishlist_items_wishlist_id_idx on public.wishlist_items (wishlist_id);
create index wishlist_items_product_id_idx on public.wishlist_items (product_id);

alter table public.wishlist_items enable row level security;

create table public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  first_name text not null,
  last_name text not null,
  line1 text not null,
  line2 text,
  city text not null,
  region text,
  postal_code text,
  country text not null,
  phone text,
  is_default boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index addresses_user_id_idx on public.addresses (user_id);

alter table public.addresses enable row level security;

-- ── carts policies ─────────────────────────────────────────────────────────

create policy "carts_select_own"
  on public.carts
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "carts_insert_own"
  on public.carts
  for insert
  with check (user_id = auth.uid() or public.is_admin());

create policy "carts_update_own"
  on public.carts
  for update
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy "carts_delete_own"
  on public.carts
  for delete
  using (user_id = auth.uid() or public.is_admin());

-- ── cart_items policies ────────────────────────────────────────────────────

create policy "cart_items_select_own"
  on public.cart_items
  for select
  using (
    exists (
      select 1 from public.carts c
      where c.id = cart_id and c.user_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "cart_items_insert_own"
  on public.cart_items
  for insert
  with check (
    exists (
      select 1 from public.carts c
      where c.id = cart_id and c.user_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "cart_items_update_own"
  on public.cart_items
  for update
  using (
    exists (
      select 1 from public.carts c
      where c.id = cart_id and c.user_id = auth.uid()
    )
    or public.is_admin()
  )
  with check (
    exists (
      select 1 from public.carts c
      where c.id = cart_id and c.user_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "cart_items_delete_own"
  on public.cart_items
  for delete
  using (
    exists (
      select 1 from public.carts c
      where c.id = cart_id and c.user_id = auth.uid()
    )
    or public.is_admin()
  );

-- ── wishlists policies ─────────────────────────────────────────────────────

create policy "wishlists_select_own"
  on public.wishlists
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "wishlists_insert_own"
  on public.wishlists
  for insert
  with check (user_id = auth.uid() or public.is_admin());

create policy "wishlists_update_own"
  on public.wishlists
  for update
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy "wishlists_delete_own"
  on public.wishlists
  for delete
  using (user_id = auth.uid() or public.is_admin());

-- ── wishlist_items policies ────────────────────────────────────────────────

create policy "wishlist_items_select_own"
  on public.wishlist_items
  for select
  using (
    exists (
      select 1 from public.wishlists w
      where w.id = wishlist_id and w.user_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "wishlist_items_insert_own"
  on public.wishlist_items
  for insert
  with check (
    exists (
      select 1 from public.wishlists w
      where w.id = wishlist_id and w.user_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "wishlist_items_update_own"
  on public.wishlist_items
  for update
  using (
    exists (
      select 1 from public.wishlists w
      where w.id = wishlist_id and w.user_id = auth.uid()
    )
    or public.is_admin()
  )
  with check (
    exists (
      select 1 from public.wishlists w
      where w.id = wishlist_id and w.user_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "wishlist_items_delete_own"
  on public.wishlist_items
  for delete
  using (
    exists (
      select 1 from public.wishlists w
      where w.id = wishlist_id and w.user_id = auth.uid()
    )
    or public.is_admin()
  );

-- ── addresses policies ─────────────────────────────────────────────────────

create policy "addresses_select_own"
  on public.addresses
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "addresses_insert_own"
  on public.addresses
  for insert
  with check (user_id = auth.uid() or public.is_admin());

create policy "addresses_update_own"
  on public.addresses
  for update
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy "addresses_delete_own"
  on public.addresses
  for delete
  using (user_id = auth.uid() or public.is_admin());
