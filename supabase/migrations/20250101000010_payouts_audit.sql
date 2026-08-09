-- 011: Seller payouts and audit logs.

create table public.seller_payouts (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  amount bigint not null check (amount > 0),
  currency text not null default 'XAF',
  status text not null default 'PENDING'
    check (status in ('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED', 'CANCELLED')),
  provider text,
  provider_reference text unique,
  payout_method jsonb,
  request_date timestamptz not null default now(),
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index seller_payouts_store_id_idx on public.seller_payouts (store_id);
create index seller_payouts_status_idx on public.seller_payouts (status);

alter table public.seller_payouts enable row level security;

create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id text,
  old_data jsonb,
  new_data jsonb,
  ip_address text,
  user_agent text,
  created_at timestamptz not null default now()
);

create index audit_logs_entity_idx on public.audit_logs (entity_type, entity_id);
create index audit_logs_actor_idx on public.audit_logs (actor_id);
create index audit_logs_created_at_idx on public.audit_logs (created_at desc);

alter table public.audit_logs enable row level security;

-- ── seller_payouts policies ────────────────────────────────────────────────

create policy "seller_payouts_select_owner"
  on public.seller_payouts
  for select
  using (
    public.is_admin()
    or public.is_store_member(store_id)
  );

create policy "seller_payouts_insert_service"
  on public.seller_payouts
  for insert
  with check (public.is_admin());

create policy "seller_payouts_update_admin"
  on public.seller_payouts
  for update
  using (public.is_admin())
  with check (public.is_admin());

create policy "seller_payouts_delete_admin"
  on public.seller_payouts
  for delete
  using (public.is_admin());

-- ── audit_logs policies ────────────────────────────────────────────────────
-- Audit trails are append-only and readable only by admins (service role).

create policy "audit_logs_select_admin"
  on public.audit_logs
  for select
  using (public.is_admin());

create policy "audit_logs_insert_service"
  on public.audit_logs
  for insert
  with check (public.is_admin());
