-- 010: Notifications, support, AI conversations, recommendations, activity.

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  type text not null,
  title text not null,
  body text,
  data jsonb,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create index notifications_user_created_idx on public.notifications (user_id, created_at desc);
create index notifications_user_read_idx on public.notifications (user_id, is_read);

alter table public.notifications enable row level security;

create table public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subject text not null,
  category text not null
    check (category in ('ORDER', 'PAYMENT', 'SHIPPING', 'REFUND', 'PRODUCT', 'SELLER', 'ACCOUNT', 'OTHER')),
  priority text not null default 'MEDIUM'
    check (priority in ('LOW', 'MEDIUM', 'HIGH', 'URGENT')),
  status text not null default 'OPEN'
    check (status in ('OPEN', 'IN_PROGRESS', 'WAITING', 'RESOLVED', 'CLOSED')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index support_tickets_user_id_idx on public.support_tickets (user_id);
create index support_tickets_status_idx on public.support_tickets (status);

alter table public.support_tickets enable row level security;

create table public.support_messages (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid not null references public.support_tickets(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  sender_role text not null default 'customer'
    check (sender_role in ('customer', 'staff')),
  body text not null,
  is_staff boolean not null default false,
  created_at timestamptz not null default now()
);

create index support_messages_ticket_id_idx on public.support_messages (ticket_id);

alter table public.support_messages enable row level security;

create table public.ai_conversations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  context_type text,
  context_id text,
  title text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index ai_conversations_user_id_idx on public.ai_conversations (user_id, created_at desc);

alter table public.ai_conversations enable row level security;

create table public.ai_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.ai_conversations(id) on delete cascade,
  role text not null check (role in ('USER', 'ASSISTANT', 'SYSTEM')),
  content text not null,
  metadata jsonb,
  created_at timestamptz not null default now()
);

create index ai_messages_conversation_id_idx on public.ai_messages (conversation_id, created_at);

alter table public.ai_messages enable row level security;

create table public.product_recommendations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  reason text,
  score numeric(6,4) not null default 0,
  created_at timestamptz not null default now()
);

create index product_recommendations_user_id_idx on public.product_recommendations (user_id);
create index product_recommendations_product_id_idx on public.product_recommendations (product_id);

alter table public.product_recommendations enable row level security;

create table public.user_activity (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  activity_type text not null
    check (activity_type in ('PRODUCT_VIEW', 'SEARCH', 'ADD_TO_CART', 'WISHLIST', 'ORDER', 'REVIEW', 'LOGIN', 'LOGOUT')),
  product_id uuid references public.products(id) on delete cascade,
  metadata jsonb,
  created_at timestamptz not null default now()
);

create index user_activity_user_created_idx on public.user_activity (user_id, created_at desc);
create index user_activity_product_id_idx on public.user_activity (product_id);

alter table public.user_activity enable row level security;

-- ── notifications policies ─────────────────────────────────────────────────

create policy "notifications_select_own"
  on public.notifications
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "notifications_insert_service"
  on public.notifications
  for insert
  with check (public.is_admin());

create policy "notifications_update_own"
  on public.notifications
  for update
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy "notifications_delete_own"
  on public.notifications
  for delete
  using (user_id = auth.uid() or public.is_admin());

-- ── support_tickets policies ───────────────────────────────────────────────

create policy "support_tickets_select_own"
  on public.support_tickets
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "support_tickets_insert_own"
  on public.support_tickets
  for insert
  with check (user_id = auth.uid() or public.is_admin());

create policy "support_tickets_update_own"
  on public.support_tickets
  for update
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy "support_tickets_delete_admin"
  on public.support_tickets
  for delete
  using (public.is_admin());

-- ── support_messages policies ──────────────────────────────────────────────

create policy "support_messages_select_own"
  on public.support_messages
  for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.support_tickets t
      where t.id = ticket_id and t.user_id = auth.uid()
    )
  );

create policy "support_messages_insert_own"
  on public.support_messages
  for insert
  with check (
    sender_id = auth.uid()
    and (
      public.is_admin()
      or exists (
        select 1 from public.support_tickets t
        where t.id = ticket_id and t.user_id = auth.uid()
      )
    )
  );

create policy "support_messages_delete_admin"
  on public.support_messages
  for delete
  using (public.is_admin());

-- ── ai_conversations policies ──────────────────────────────────────────────

create policy "ai_conversations_select_own"
  on public.ai_conversations
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "ai_conversations_insert_own"
  on public.ai_conversations
  for insert
  with check (user_id = auth.uid() or public.is_admin());

create policy "ai_conversations_update_own"
  on public.ai_conversations
  for update
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy "ai_conversations_delete_own"
  on public.ai_conversations
  for delete
  using (user_id = auth.uid() or public.is_admin());

-- ── ai_messages policies ───────────────────────────────────────────────────

create policy "ai_messages_select_own"
  on public.ai_messages
  for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.ai_conversations c
      where c.id = conversation_id and c.user_id = auth.uid()
    )
  );

create policy "ai_messages_insert_own"
  on public.ai_messages
  for insert
  with check (
    public.is_admin()
    or exists (
      select 1 from public.ai_conversations c
      where c.id = conversation_id and c.user_id = auth.uid()
    )
  );

create policy "ai_messages_delete_admin"
  on public.ai_messages
  for delete
  using (public.is_admin());

-- ── product_recommendations policies ───────────────────────────────────────

create policy "product_recommendations_select_own"
  on public.product_recommendations
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "product_recommendations_insert_service"
  on public.product_recommendations
  for insert
  with check (public.is_admin());

create policy "product_recommendations_delete_admin"
  on public.product_recommendations
  for delete
  using (public.is_admin());

-- ── user_activity policies ─────────────────────────────────────────────────
-- Behavioral data is internal. It is written and read only by server-side
-- code (service role) and admins; users never query it directly.

create policy "user_activity_select_admin"
  on public.user_activity
  for select
  using (public.is_admin());

create policy "user_activity_insert_service"
  on public.user_activity
  for insert
  with check (public.is_admin());

create policy "user_activity_delete_admin"
  on public.user_activity
  for delete
  using (public.is_admin());
