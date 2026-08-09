-- 003: User profiles.
--
-- Profiles are created automatically from auth.users by a trigger so that a
-- profile always exists for every authenticated user.

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  first_name text,
  last_name text,
  avatar_url text,
  phone text,
  email_verified boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index profiles_email_idx on public.profiles (email);
create index profiles_created_at_idx on public.profiles (created_at desc);

alter table public.profiles enable row level security;

-- Users manage their own profile; admins manage any profile.
create policy "profiles_select_own"
  on public.profiles
  for select
  using (id = auth.uid() or public.is_admin());

create policy "profiles_update_own"
  on public.profiles
  for update
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

-- Profile rows are only created by the trigger below (or the service layer).
create policy "profiles_insert_trigger"
  on public.profiles
  for insert
  with check (public.is_admin());

-- Auto-create a profile whenever an auth user is created.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, email_verified)
  values (
    new.id,
    coalesce(new.email, ''),
    new.email_confirmed_at is not null
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
