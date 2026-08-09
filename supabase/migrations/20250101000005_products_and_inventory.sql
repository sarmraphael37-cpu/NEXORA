-- 006: Products, media, variants, attributes, and inventory.
--
-- Prices are stored as integers (bigint) in the marketplace currency — never
-- floating point. All money math is performed in the service layer.

create table public.products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  category_id uuid references public.categories(id) on delete set null,
  brand_id uuid references public.brands(id) on delete set null,
  name text not null,
  slug text not null,
  description text,
  short_description text,
  price bigint not null check (price >= 0),
  compare_at_price bigint check (compare_at_price is null or compare_at_price >= 0),
  currency text not null default 'XAF',
  sku text,
  status text not null default 'DRAFT'
    check (status in ('DRAFT', 'PENDING', 'ACTIVE', 'ARCHIVED', 'REJECTED')),
  stock_status text not null default 'OUT_OF_STOCK'
    check (stock_status in ('IN_STOCK', 'LOW_STOCK', 'OUT_OF_STOCK')),
  weight_kg numeric(10,3),
  length_cm numeric(10,2),
  width_cm numeric(10,2),
  height_cm numeric(10,2),
  meta_title text,
  meta_description text,
  seo_keywords text[],
  is_featured boolean not null default false,
  views_count bigint not null default 0,
  rejection_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (store_id, slug)
);

create index products_store_id_idx on public.products (store_id);
create index products_category_id_idx on public.products (category_id);
create index products_brand_id_idx on public.products (brand_id);
create index products_slug_idx on public.products (slug);
create index products_status_idx on public.products (status);
create index products_featured_idx on public.products (is_featured) where status = 'ACTIVE';
create index products_price_idx on public.products (price);
create index products_created_at_idx on public.products (created_at desc);

alter table public.products enable row level security;

create table public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  url text not null,
  alt_text text,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

create index product_images_product_sort_idx on public.product_images (product_id, sort_order);

alter table public.product_images enable row level security;

create table public.product_variants (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  sku text,
  attributes jsonb not null default '{}'::jsonb,
  price bigint check (price is null or price >= 0),
  compare_at_price bigint check (compare_at_price is null or compare_at_price >= 0),
  quantity int not null default 0 check (quantity >= 0),
  weight_kg numeric(10,3),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index product_variants_product_id_idx on public.product_variants (product_id);
create index product_variants_attributes_idx on public.product_variants using gin (attributes);

alter table public.product_variants enable row level security;

create table public.product_attributes (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  name text not null,
  value text not null,
  is_filterable boolean not null default false,
  is_variant boolean not null default false,
  sort_order int not null default 0,
  unique (product_id, name, value)
);

create index product_attributes_product_id_idx on public.product_attributes (product_id);
create index product_attributes_filterable_idx on public.product_attributes (product_id, name) where is_filterable = true;

alter table public.product_attributes enable row level security;

-- Per-product and per-variant stock.
create table public.inventory (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  variant_id uuid references public.product_variants(id) on delete cascade,
  quantity int not null default 0 check (quantity >= 0),
  reserved_quantity int not null default 0 check (reserved_quantity >= 0),
  reorder_level int not null default 5,
  sku text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (product_id, variant_id)
);

create index inventory_product_id_idx on public.inventory (product_id);
create index inventory_variant_id_idx on public.inventory (variant_id);

alter table public.inventory enable row level security;

-- Audit trail for every stock change. Prevents silent inventory drift.
create table public.inventory_movements (
  id uuid primary key default gen_random_uuid(),
  inventory_id uuid not null references public.inventory(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  variant_id uuid references public.product_variants(id) on delete cascade,
  movement_type text not null
    check (movement_type in ('SALE', 'RETURN', 'RESTOCK', 'ADJUSTMENT', 'RESERVATION', 'RELEASE')),
  quantity int not null,
  reference_type text,
  reference_id uuid,
  note text,
  created_at timestamptz not null default now()
);

create index inventory_movements_inventory_id_idx on public.inventory_movements (inventory_id);
create index inventory_movements_product_id_idx on public.inventory_movements (product_id);
create index inventory_movements_created_at_idx on public.inventory_movements (created_at desc);

alter table public.inventory_movements enable row level security;

-- ── products policies ──────────────────────────────────────────────────────

-- Public can browse ACTIVE products; members and admins see all store products.
create policy "products_select_active"
  on public.products
  for select
  using (status = 'ACTIVE' or public.is_store_member(store_id) or public.is_admin());

create policy "products_insert_member"
  on public.products
  for insert
  with check (public.is_store_member(store_id) or public.is_admin());

create policy "products_update_member"
  on public.products
  for update
  using (public.is_store_member(store_id) or public.is_admin())
  with check (public.is_store_member(store_id) or public.is_admin());

create policy "products_delete_member"
  on public.products
  for delete
  using (public.is_store_member(store_id) or public.is_admin());

-- ── product_images policies ────────────────────────────────────────────────

create policy "product_images_select_public"
  on public.product_images
  for select
  using (
    public.is_store_member_for_product(product_id)
    or public.is_admin()
    or exists (
      select 1 from public.products p
      where p.id = product_id and p.status = 'ACTIVE'
    )
  );

create policy "product_images_insert_member"
  on public.product_images
  for insert
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "product_images_update_member"
  on public.product_images
  for update
  using (public.is_store_member_for_product(product_id) or public.is_admin())
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "product_images_delete_member"
  on public.product_images
  for delete
  using (public.is_store_member_for_product(product_id) or public.is_admin());

-- ── product_variants policies ──────────────────────────────────────────────

create policy "product_variants_select_public"
  on public.product_variants
  for select
  using (
    public.is_store_member_for_product(product_id)
    or public.is_admin()
    or exists (
      select 1 from public.products p
      where p.id = product_id and p.status = 'ACTIVE'
    )
  );

create policy "product_variants_insert_member"
  on public.product_variants
  for insert
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "product_variants_update_member"
  on public.product_variants
  for update
  using (public.is_store_member_for_product(product_id) or public.is_admin())
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "product_variants_delete_member"
  on public.product_variants
  for delete
  using (public.is_store_member_for_product(product_id) or public.is_admin());

-- ── product_attributes policies ────────────────────────────────────────────

create policy "product_attributes_select_public"
  on public.product_attributes
  for select
  using (
    public.is_store_member_for_product(product_id)
    or public.is_admin()
    or exists (
      select 1 from public.products p
      where p.id = product_id and p.status = 'ACTIVE'
    )
  );

create policy "product_attributes_insert_member"
  on public.product_attributes
  for insert
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "product_attributes_update_member"
  on public.product_attributes
  for update
  using (public.is_store_member_for_product(product_id) or public.is_admin())
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "product_attributes_delete_member"
  on public.product_attributes
  for delete
  using (public.is_store_member_for_product(product_id) or public.is_admin());

-- ── inventory policies ─────────────────────────────────────────────────────

create policy "inventory_select_member"
  on public.inventory
  for select
  using (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "inventory_insert_member"
  on public.inventory
  for insert
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "inventory_update_member"
  on public.inventory
  for update
  using (public.is_store_member_for_product(product_id) or public.is_admin())
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "inventory_delete_admin"
  on public.inventory
  for delete
  using (public.is_admin());

-- ── inventory_movements policies ───────────────────────────────────────────

create policy "inventory_movements_select_member"
  on public.inventory_movements
  for select
  using (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "inventory_movements_insert_member"
  on public.inventory_movements
  for insert
  with check (public.is_store_member_for_product(product_id) or public.is_admin());

create policy "inventory_movements_delete_admin"
  on public.inventory_movements
  for delete
  using (public.is_admin());
