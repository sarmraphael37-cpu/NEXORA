-- 009: Reviews, review media, and coupons.

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  order_item_id uuid references public.order_items(id) on delete set null,
  rating int not null check (rating between 1 and 5),
  title text,
  comment text,
  status text not null default 'PENDING'
    check (status in ('PENDING', 'APPROVED', 'HIDDEN', 'REPORTED')),
  is_verified_purchase boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- A user can review a product only once.
  unique (product_id, user_id)
);

create index reviews_product_id_idx on public.reviews (product_id);
create index reviews_user_id_idx on public.reviews (user_id);
create index reviews_product_status_idx on public.reviews (product_id, status);
create index reviews_created_at_idx on public.reviews (created_at desc);

alter table public.reviews enable row level security;

create table public.review_images (
  id uuid primary key default gen_random_uuid(),
  review_id uuid not null references public.reviews(id) on delete cascade,
  url text not null,
  created_at timestamptz not null default now()
);

create index review_images_review_id_idx on public.review_images (review_id);

alter table public.review_images enable row level security;

create table public.coupons (
  id uuid primary key default gen_random_uuid(),
  -- NULL store_id means a marketplace-wide coupon.
  store_id uuid references public.stores(id) on delete cascade,
  code text not null unique,
  type text not null check (type in ('PERCENTAGE', 'FIXED')),
  value bigint not null check (value > 0),
  min_order_amount bigint check (min_order_amount is null or min_order_amount >= 0),
  max_discount_amount bigint check (max_discount_amount is null or max_discount_amount >= 0),
  usage_limit int check (usage_limit is null or usage_limit > 0),
  used_count int not null default 0 check (used_count >= 0),
  starts_at timestamptz,
  expires_at timestamptz,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index coupons_store_id_idx on public.coupons (store_id);
create index coupons_expires_at_idx on public.coupons (expires_at);

alter table public.coupons enable row level security;

create table public.coupon_usage (
  id uuid primary key default gen_random_uuid(),
  coupon_id uuid not null references public.coupons(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  order_id uuid references public.orders(id) on delete cascade,
  discount_amount bigint not null check (discount_amount >= 0),
  used_at timestamptz not null default now(),
  unique (coupon_id, order_id)
);

create index coupon_usage_coupon_id_idx on public.coupon_usage (coupon_id);
create index coupon_usage_user_id_idx on public.coupon_usage (user_id);

alter table public.coupon_usage enable row level security;

-- carts.coupon_id was deferred until coupons existed; wire it up now.
alter table public.carts
  add column coupon_id uuid references public.coupons(id) on delete set null;

-- ── reviews policies ───────────────────────────────────────────────────────

-- Public reads approved reviews; authors read their own; admins read all.
create policy "reviews_select_public"
  on public.reviews
  for select
  using (status = 'APPROVED' or user_id = auth.uid() or public.is_admin());

-- Authors submit their own reviews. Verified-purchase enforcement happens in
-- the service layer; moderation status defaults to PENDING.
create policy "reviews_insert_owner"
  on public.reviews
  for insert
  with check (user_id = auth.uid() or public.is_admin());

create policy "reviews_update_owner"
  on public.reviews
  for update
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy "reviews_delete_owner"
  on public.reviews
  for delete
  using (user_id = auth.uid() or public.is_admin());

-- ── review_images policies ─────────────────────────────────────────────────

create policy "review_images_select_public"
  on public.review_images
  for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.reviews r
      where r.id = review_id
        and (r.status = 'APPROVED' or r.user_id = auth.uid())
    )
  );

create policy "review_images_insert_owner"
  on public.review_images
  for insert
  with check (
    public.is_admin()
    or exists (
      select 1 from public.reviews r
      where r.id = review_id and r.user_id = auth.uid()
    )
  );

create policy "review_images_update_owner"
  on public.review_images
  for update
  using (
    public.is_admin()
    or exists (
      select 1 from public.reviews r
      where r.id = review_id and r.user_id = auth.uid()
    )
  )
  with check (
    public.is_admin()
    or exists (
      select 1 from public.reviews r
      where r.id = review_id and r.user_id = auth.uid()
    )
  );

create policy "review_images_delete_owner"
  on public.review_images
  for delete
  using (
    public.is_admin()
    or exists (
      select 1 from public.reviews r
      where r.id = review_id and r.user_id = auth.uid()
    )
  );

-- ── coupons policies ───────────────────────────────────────────────────────

-- Active coupons are readable so customers can see current promotions.
create policy "coupons_select_active"
  on public.coupons
  for select
  using (is_active = true or public.is_admin());

create policy "coupons_insert_admin"
  on public.coupons
  for insert
  with check (
    public.is_admin()
    or (store_id is not null and public.is_store_member(store_id))
  );

create policy "coupons_update_admin"
  on public.coupons
  for update
  using (
    public.is_admin()
    or (store_id is not null and public.is_store_member(store_id))
  )
  with check (
    public.is_admin()
    or (store_id is not null and public.is_store_member(store_id))
  );

create policy "coupons_delete_admin"
  on public.coupons
  for delete
  using (
    public.is_admin()
    or (store_id is not null and public.is_store_member(store_id))
  );

-- ── coupon_usage policies ──────────────────────────────────────────────────

create policy "coupon_usage_select_owner"
  on public.coupon_usage
  for select
  using (
    user_id = auth.uid()
    or public.is_admin()
    or exists (
      select 1 from public.coupons c
      where c.id = coupon_id
        and c.store_id is not null
        and public.is_store_member(c.store_id)
    )
  );

create policy "coupon_usage_insert_service"
  on public.coupon_usage
  for insert
  with check (public.is_admin());

create policy "coupon_usage_delete_admin"
  on public.coupon_usage
  for delete
  using (public.is_admin());
