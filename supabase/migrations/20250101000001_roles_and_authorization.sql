-- 002: Roles and authorization helper functions.
--
-- Authorization helpers are SECURITY DEFINER so they can be used from RLS
-- policies without recursing through their own RLS. They only ever evaluate
-- the caller's own session via auth.uid().

create table public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('CUSTOMER', 'SELLER', 'ADMIN', 'SUPER_ADMIN')),
  created_at timestamptz not null default now(),
  primary key (user_id, role)
);

alter table public.user_roles enable row level security;

-- Every user may read their own roles (used to render role-based UI).
create policy "user_roles_select_own"
  on public.user_roles
  for select
  using (user_id = auth.uid() or public.is_admin());

-- Role assignment is performed by the service layer with the service role,
-- or by admins through the service layer. No direct writes from the client.
create policy "user_roles_admin_insert"
  on public.user_roles
  for insert
  with check (public.is_admin());

create policy "user_roles_admin_delete"
  on public.user_roles
  for delete
  using (public.is_admin());

-- True if the caller holds the given role.
create or replace function public.has_role(required text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.user_roles
    where user_id = auth.uid() and role = required
  );
$$;

-- True if the caller is an ADMIN or SUPER_ADMIN.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.user_roles
    where user_id = auth.uid() and role in ('ADMIN', 'SUPER_ADMIN')
  );
$$;

-- True if the caller is the SUPER_ADMIN.
create or replace function public.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.user_roles
    where user_id = auth.uid() and role = 'SUPER_ADMIN'
  );
$$;

-- True if the caller is a SELLER (has the SELLER role).
create or replace function public.is_seller()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.has_role('SELLER');
$$;

-- The caller's effective (highest privilege) role, or NULL when anonymous.
create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role
  from public.user_roles
  where user_id = auth.uid()
  order by case role
    when 'SUPER_ADMIN' then 0
    when 'ADMIN' then 1
    when 'SELLER' then 2
    else 3
  end
  limit 1;
$$;
