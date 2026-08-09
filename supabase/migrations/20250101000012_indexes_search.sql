-- 013: Performance indexes and search.

-- Products
create index products_store_id_idx on public.products (store_id);
create index products_category_id_idx on public.products (category_id);
create index products_status_price_idx on public.products (status, price);
create index products_created_at_idx on public.products (created_at desc);

-- Products in a category
create index product_categories_category_id_idx on public.product_categories (category_id);

-- Full-text search over products (title + description + brand).
alter table public.products
  add column search_vector tsvector;

create or replace function public.products_search_vector()
returns trigger
language plpgsql
as $$
begin
  new.search_vector :=
    setweight(to_tsvector('simple', coalesce(new.title, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(new.description, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(new.brand, '')), 'C');
  return new;
end;
$$;

create trigger products_search_vector_trigger
  before insert or update of title, description, brand
  on public.products
  for each row execute function public.products_search_vector();

create index products_search_idx on public.products
  using gin (search_vector);

-- Full-text search over stores.
alter table public.stores
  add column search_vector tsvector;

create or replace function public.stores_search_vector()
returns trigger
language plpgsql
as $$
begin
  new.search_vector :=
    setweight(to_tsvector('simple', coalesce(new.name, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(new.description, '')), 'B');
  return new;
end;
$$;

create trigger stores_search_vector_trigger
  before insert or update of name, description
  on public.stores
  for each row execute function public.stores_search_vector();

create index stores_search_idx on public.stores
  using gin (search_vector);

-- Full-text search over AI assistant messages.
alter table public.ai_messages
  add column search_vector tsvector;

create or replace function public.ai_messages_search_vector()
returns trigger
language plpgsql
as $$
begin
  new.search_vector :=
    setweight(to_tsvector('simple', coalesce(new.content, '')), 'A');
  return new;
end;
$$;

create trigger ai_messages_search_vector_trigger
  before insert or update of content
  on public.ai_messages
  for each row execute function public.ai_messages_search_vector();

create index ai_messages_search_idx on public.ai_messages
  using gin (search_vector);

-- Optimize the hot inventory query path: current stock per product variant.
create index inventory_lookup_idx
  on public.inventory (product_id, variant_id, stock);

-- Ordering order items by status for seller dashboards.
create index order_items_store_status_idx on public.order_items (store_id, status);

-- Shipping lookup by carrier + tracking number.
create index shipments_carrier_tracking_idx on public.shipments (carrier, tracking_number);
