-- 008: Orders, payments, and shipments.
--
-- Order money is stored as bigint in the marketplace currency. Totals are
-- always computed server-side at creation time — never trusted from the
-- client.

-- Human-friendly order numbers, e.g. NX-2025-000042.
create sequence public.order_number_seq;

create or replace function public.generate_order_number()
returns text
language sql
stable
as $$
  select 'NX-'
    || to_char(now(), 'YYYY')
    || '-'
    || lpad(nextval('public.order_number_seq')::text, 6, '0');
$$;

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  user_id uuid not null references auth.users(id) on delete restrict,
  status text not null default 'PENDING'
    check (status in (
      'PENDING', 'PAYMENT_PENDING', 'PAID', 'PROCESSING', 'SHIPPED',
      'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED', 'REFUNDED',
      'RETURN_REQUESTED', 'RETURNED', 'FAILED'
    )),
  currency text not null default 'XAF',
  subtotal bigint not null default 0 check (subtotal >= 0),
  discount_amount bigint not null default 0 check (discount_amount >= 0),
  shipping_amount bigint not null default 0 check (shipping_amount >= 0),
  tax_amount bigint not null default 0 check (tax_amount >= 0),
  total_amount bigint not null default 0 check (total_amount >= 0),
  coupon_id uuid references public.coupons(id) on delete set null,
  shipping_address jsonb not null,
  billing_address jsonb,
  shipping_method text,
  tracking_number text,
  notes text,
  placed_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (total_amount = subtotal - discount_amount + shipping_amount + tax_amount)
);

create index orders_user_id_placed_idx on public.orders (user_id, placed_at desc);
create index orders_status_idx on public.orders (status);
create index orders_order_number_idx on public.orders (order_number);

alter table public.orders enable row level security;

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  store_id uuid not null references public.stores(id) on delete restrict,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  variant_id uuid references public.product_variants(id) on delete set null,
  variant_label text,
  quantity int not null check (quantity > 0),
  unit_price bigint not null check (unit_price >= 0),
  line_total bigint not null check (line_total >= 0),
  commission_amount bigint,
  seller_earnings bigint,
  status text not null default 'PENDING'
    check (status in (
      'PENDING', 'PROCESSING', 'SHIPPED', 'OUT_FOR_DELIVERY', 'DELIVERED',
      'CANCELLED', 'RETURN_REQUESTED', 'RETURNED'
    )),
  created_at timestamptz not null default now()
);

create index order_items_order_id_idx on public.order_items (order_id);
create index order_items_store_id_idx on public.order_items (store_id);
create index order_items_product_id_idx on public.order_items (product_id);

alter table public.order_items enable row level security;

create table public.order_status_history (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  from_status text,
  to_status text not null,
  changed_by uuid references auth.users(id) on delete set null,
  note text,
  created_at timestamptz not null default now()
);

create index order_status_history_order_idx on public.order_status_history (order_id, created_at);

alter table public.order_status_history enable row level security;

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete restrict,
  user_id uuid not null references auth.users(id) on delete restrict,
  provider text not null
    check (provider in ('FLUTTERWAVE', 'STRIPE', 'PAYPAL', 'PAYSTACK', 'MANUAL')),
  method text not null default 'CARD'
    check (method in ('CARD', 'MOBILE_MONEY', 'BANK_TRANSFER', 'CASH_ON_DELIVERY', 'WALLET')),
  amount bigint not null check (amount > 0),
  currency text not null default 'XAF',
  status text not null default 'PENDING'
    check (status in ('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED', 'REFUNDED', 'CANCELLED')),
  -- Unique provider reference makes webhook handling idempotent.
  provider_reference text unique,
  paid_at timestamptz,
  metadata jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index payments_order_id_idx on public.payments (order_id);
create index payments_user_id_idx on public.payments (user_id);
create index payments_status_idx on public.payments (status);

alter table public.payments enable row level security;

create table public.payment_transactions (
  id uuid primary key default gen_random_uuid(),
  payment_id uuid not null references public.payments(id) on delete cascade,
  provider text not null,
  provider_reference text,
  amount bigint not null,
  currency text not null default 'XAF',
  status text not null,
  raw_response jsonb,
  created_at timestamptz not null default now()
);

create index payment_transactions_payment_id_idx on public.payment_transactions (payment_id);
create index payment_transactions_provider_ref_idx on public.payment_transactions (provider_reference);

alter table public.payment_transactions enable row level security;

create table public.shipments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  carrier text,
  tracking_number text,
  status text not null default 'PENDING'
    check (status in (
      'PENDING', 'LABEL_CREATED', 'PICKED_UP', 'IN_TRANSIT',
      'OUT_FOR_DELIVERY', 'DELIVERED', 'FAILED', 'RETURNED'
    )),
  shipped_at timestamptz,
  delivered_at timestamptz,
  estimated_delivery timestamptz,
  address jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index shipments_order_id_idx on public.shipments (order_id);
create index shipments_tracking_number_idx on public.shipments (tracking_number);

alter table public.shipments enable row level security;

-- Auto-generate order numbers on insert.
create or replace function public.set_order_number()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.order_number is null then
    new.order_number := public.generate_order_number();
  end if;
  return new;
end;
$$;

create trigger orders_set_order_number
  before insert on public.orders
  for each row execute function public.set_order_number();

-- ── orders policies ────────────────────────────────────────────────────────

-- Owners see their own orders; sellers see orders containing their items;
-- admins see everything.
create policy "orders_select_owner"
  on public.orders
  for select
  using (
    user_id = auth.uid()
    or public.is_admin()
    or exists (
      select 1
      from public.order_items oi
      join public.store_members sm on sm.store_id = oi.store_id
      where oi.order_id = orders.id and sm.user_id = auth.uid()
    )
  );

create policy "orders_insert_owner"
  on public.orders
  for insert
  with check (user_id = auth.uid() or public.is_admin());

create policy "orders_update_admin"
  on public.orders
  for update
  using (public.is_admin())
  with check (public.is_admin());

create policy "orders_delete_admin"
  on public.orders
  for delete
  using (public.is_admin());

-- ── order_items policies ───────────────────────────────────────────────────

create policy "order_items_select_owner"
  on public.order_items
  for select
  using (
    public.is_admin()
    or public.is_store_member(store_id)
    or exists (
      select 1 from public.orders o
      where o.id = order_id and o.user_id = auth.uid()
    )
  );

create policy "order_items_insert_service"
  on public.order_items
  for insert
  with check (public.is_admin());

create policy "order_items_update_seller"
  on public.order_items
  for update
  using (public.is_admin() or public.is_store_member(store_id))
  with check (public.is_admin() or public.is_store_member(store_id));

create policy "order_items_delete_admin"
  on public.order_items
  for delete
  using (public.is_admin());

-- ── order_status_history policies ──────────────────────────────────────────

create policy "order_status_history_select_owner"
  on public.order_status_history
  for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.orders o
      where o.id = order_id
        and (o.user_id = auth.uid()
             or exists (
               select 1 from public.order_items oi
               join public.store_members sm on sm.store_id = oi.store_id
               where oi.order_id = o.id and sm.user_id = auth.uid()
             ))
    )
  );

create policy "order_status_history_insert_service"
  on public.order_status_history
  for insert
  with check (public.is_admin());

create policy "order_status_history_delete_admin"
  on public.order_status_history
  for delete
  using (public.is_admin());

-- ── payments policies ──────────────────────────────────────────────────────

create policy "payments_select_owner"
  on public.payments
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "payments_insert_service"
  on public.payments
  for insert
  with check (public.is_admin());

create policy "payments_update_admin"
  on public.payments
  for update
  using (public.is_admin())
  with check (public.is_admin());

create policy "payments_delete_admin"
  on public.payments
  for delete
  using (public.is_admin());

-- ── payment_transactions policies ──────────────────────────────────────────

create policy "payment_transactions_select_owner"
  on public.payment_transactions
  for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.payments p
      where p.id = payment_id and p.user_id = auth.uid()
    )
  );

create policy "payment_transactions_insert_service"
  on public.payment_transactions
  for insert
  with check (public.is_admin());

create policy "payment_transactions_delete_admin"
  on public.payment_transactions
  for delete
  using (public.is_admin());

-- ── shipments policies ─────────────────────────────────────────────────────

create policy "shipments_select_owner"
  on public.shipments
  for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.orders o
      where o.id = order_id
        and (o.user_id = auth.uid()
             or exists (
               select 1 from public.order_items oi
               join public.store_members sm on sm.store_id = oi.store_id
               where oi.order_id = o.id and sm.user_id = auth.uid()
             ))
    )
  );

create policy "shipments_insert_admin"
  on public.shipments
  for insert
  with check (public.is_admin());

create policy "shipments_update_admin"
  on public.shipments
  for update
  using (public.is_admin())
  with check (public.is_admin());

create policy "shipments_delete_admin"
  on public.shipments
  for delete
  using (public.is_admin());
