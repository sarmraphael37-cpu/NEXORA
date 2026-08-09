-- 001: Shared infrastructure.
-- Extensions are intentionally minimal so migrations stay portable.
-- gen_random_uuid() is available in core PostgreSQL (>= 13).

-- Shared trigger used by every table with an updated_at column.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
