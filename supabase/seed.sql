-- Development seed data. Run via `supabase db reset` (migrations first, then
-- this file) or applied directly against a fresh database by the validation
-- script. All passwords below are the literal string "password123".
--
-- Money columns are bigint (integer XAF). Never use floating point.

create extension if not exists pgcrypto;

-- ── Auth users (passwords: password123) ─────────────────────────────────────

insert into auth.users (id, email, encrypted_password, email_confirmed_at, role, aud)
values
  ('00000000-0000-0000-0000-000000000001', 'superadmin@nexora.dev', crypt('password123', gen_salt('bf')), now(), 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-000000000002', 'admin@nexora.dev',       crypt('password123', gen_salt('bf')), now(), 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-000000000003', 'seller@acme.dev',        crypt('password123', gen_salt('bf')), now(), 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-000000000004', 'seller@globotech.dev',   crypt('password123', gen_salt('bf')), now(), 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-000000000005', 'customer@nexora.dev',    crypt('password123', gen_salt('bf')), now(), 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-000000000006', 'buyer@nexora.dev',       crypt('password123', gen_salt('bf')), now(), 'authenticated', 'authenticated')
on conflict (id) do nothing;

-- Profiles are created automatically by the on_auth_user_created trigger.

-- ── Roles ───────────────────────────────────────────────────────────────────

insert into public.user_roles (user_id, role) values
  ('00000000-0000-0000-0000-000000000001', 'SUPER_ADMIN'),
  ('00000000-0000-0000-0000-000000000002', 'ADMIN'),
  ('00000000-0000-0000-0000-000000000003', 'SELLER'),
  ('00000000-0000-0000-0000-000000000004', 'SELLER'),
  ('00000000-0000-0000-0000-000000000005', 'CUSTOMER'),
  ('00000000-0000-0000-0000-000000000006', 'CUSTOMER')
on conflict (user_id, role) do nothing;

-- ── Profile details ─────────────────────────────────────────────────────────

update public.profiles set
  first_name = case id
    when '00000000-0000-0000-0000-000000000001' then 'Amina'
    when '00000000-0000-0000-0000-000000000002' then 'Jean'
    when '00000000-0000-0000-0000-000000000003' then 'Marc'
    when '00000000-0000-0000-0000-000000000004' then 'Nadia'
    when '00000000-0000-0000-0000-000000000005' then 'Fadwa'
    when '00000000-0000-0000-0000-000000000006' then 'Samuel'
  end,
  last_name = case id
    when '00000000-0000-0000-0000-000000000001' then 'Diop'
    when '00000000-0000-0000-0000-000000000002' then 'Mbappe'
    when '00000000-0000-0000-0000-000000000003' then 'Nkoa'
    when '00000000-0000-0000-0000-000000000004' then 'Tchouameni'
    when '00000000-0000-0000-0000-000000000005' then 'Kamdem'
    when '00000000-0000-0000-0000-000000000006' then 'Essomba'
  end,
  phone = '+237 6' || right(id::text, 5)
where id in (
  '00000000-0000-0000-0000-000000000001',
  '00000000-0000-0000-0000-000000000002',
  '00000000-0000-0000-0000-000000000003',
  '00000000-0000-0000-0000-000000000004',
  '00000000-0000-0000-0000-000000000005',
  '00000000-0000-0000-0000-000000000006'
);

-- ── Categories ──────────────────────────────────────────────────────────────

insert into public.categories (id, name, slug, description, sort_order) values
  ('10000000-0000-0000-0000-000000000001', 'Electronics', 'electronics', 'Phones, laptops, audio and accessories', 1),
  ('10000000-0000-0000-0000-000000000002', 'Fashion',    'fashion',    'Clothing, shoes and accessories', 2),
  ('10000000-0000-0000-0000-000000000003', 'Home & Living', 'home-living', 'Furniture, decor and kitchenware', 3),
  ('10000000-0000-0000-0000-000000000004', 'Beauty',     'beauty',     'Skincare, cosmetics and fragrances', 4),
  ('10000000-0000-0000-0000-000000000005', 'Sports',     'sports',     'Sportswear, equipment and fitness', 5)
on conflict (id) do nothing;

insert into public.categories (id, name, slug, description, parent_id, sort_order) values
  ('11000000-0000-0000-0000-000000000001', 'Mobile Phones', 'mobile-phones', 'Smartphones and feature phones', '10000000-0000-0000-0000-000000000001', 1),
  ('11000000-0000-0000-0000-000000000002', 'Laptops', 'laptops', 'Laptops and notebooks', '10000000-0000-0000-0000-000000000001', 2),
  ('11000000-0000-0000-0000-000000000003', 'Audio', 'audio', 'Headphones, speakers and earbuds', '10000000-0000-0000-0000-000000000001', 3),
  ('11000000-0000-0000-0000-000000000004', 'Men', 'men', 'Menswear', '10000000-0000-0000-0000-000000000002', 1),
  ('11000000-0000-0000-0000-000000000005', 'Women', 'women', 'Womenswear', '10000000-0000-0000-0000-000000000002', 2)
on conflict (id) do nothing;

-- ── Brands ──────────────────────────────────────────────────────────────────

insert into public.brands (id, name, slug, description) values
  ('20000000-0000-0000-0000-000000000001', 'Aurora',   'aurora',   'Premium consumer electronics'),
  ('20000000-0000-0000-0000-000000000002', 'Karma',    'karma',    'Ethical streetwear'),
  ('20000000-0000-0000-0000-000000000003', 'Solstice', 'solstice', 'Skincare and cosmetics'),
  ('20000000-0000-0000-0000-000000000004', 'Volt',     'volt',     'Fitness equipment and apparel')
on conflict (id) do nothing;

-- ── Stores ──────────────────────────────────────────────────────────────────

insert into public.stores (id, owner_id, name, slug, description, status, verification_status, commission_rate) values
  ('30000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000003', 'Acme Electronics', 'acme-electronics', 'Consumer electronics and accessories at great prices.', 'ACTIVE', 'VERIFIED', 5.00),
  ('30000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000004', 'Globo Tech', 'globo-tech', 'Latest gadgets, audio gear and smart devices.', 'ACTIVE', 'VERIFIED', 6.00)
on conflict (id) do nothing;

insert into public.store_members (store_id, user_id, role) values
  ('30000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000003', 'owner'),
  ('30000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000004', 'owner')
on conflict (store_id, user_id) do nothing;

-- ── Products ────────────────────────────────────────────────────────────────

insert into public.products (id, store_id, category_id, brand_id, name, slug, description, short_description, price, compare_at_price, sku, status, stock_status, is_featured, seo_keywords) values
  ('40000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001', '11000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001', 'Aurora X1 Smartphone', 'aurora-x1-smartphone', '6.7-inch AMOLED display, 256GB storage, 48MP triple camera and 5000mAh battery.', 'Flagship smartphone with pro camera system.', 350000, 399000, 'ACME-X1-256', 'ACTIVE', 'IN_STOCK', true, array['smartphone','aurora','android']),
  ('40000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000001', '11000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000001', 'Aurora Beats Pro Headphones', 'aurora-beats-pro-headphones', 'Wireless over-ear headphones with active noise cancellation and 40-hour battery life.', 'Premium ANC wireless headphones.', 85000, 99900, 'ACME-BP-100', 'ACTIVE', 'IN_STOCK', true, array['headphones','audio','wireless']),
  ('40000000-0000-0000-0000-000000000003', '30000000-0000-0000-0000-000000000001', '11000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001', 'Aurora Book 14 Laptop', 'aurora-book-14-laptop', '14-inch 2.8K display, Intel Core i7, 16GB RAM, 512GB NVMe SSD.', 'Ultrabook for work and creation.', 685000, null, 'ACME-B14-512', 'ACTIVE', 'LOW_STOCK', false, array['laptop','ultrabook','aurora']),
  ('40000000-0000-0000-0000-000000000004', '30000000-0000-0000-0000-000000000002', '11000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000001', 'Volt Fit Earbuds', 'volt-fit-earbuds', 'Sweat-proof true wireless earbuds with wireless charging case.', 'Sport earbuds with charging case.', 32000, 40000, 'VOLT-FE-100', 'ACTIVE', 'IN_STOCK', true, array['earbuds','sport','audio']),
  ('40000000-0000-0000-0000-000000000005', '30000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000005', '20000000-0000-0000-0000-000000000004', 'Volt Runner Sneakers', 'volt-runner-sneakers', 'Lightweight performance running shoes with responsive foam midsole.', 'Performance running sneakers.', 45000, null, 'VOLT-RS-42', 'ACTIVE', 'IN_STOCK', false, array['sneakers','running','volt']),
  ('40000000-0000-0000-0000-000000000006', '30000000-0000-0000-0000-000000000001', '11000000-0000-0000-0000-000000000004', '20000000-0000-0000-0000-000000000002', 'Karma Oversized Tee', 'karma-oversized-tee', 'Heavyweight cotton oversized t-shirt in unisex fit.', 'Heavyweight cotton tee.', 12000, 15000, 'KARMA-TEE-L', 'ACTIVE', 'IN_STOCK', false, array['t-shirt','streetwear','karma'])
on conflict (id) do nothing;

insert into public.product_images (product_id, url, alt_text, sort_order) values
  ('40000000-0000-0000-0000-000000000001', 'https://images.unsplash.com/photo-1598327105666-5b89351aff97', 'Aurora X1 front view', 1),
  ('40000000-0000-0000-0000-000000000002', 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e', 'Aurora Beats Pro headphones', 1),
  ('40000000-0000-0000-0000-000000000003', 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853', 'Aurora Book 14 laptop', 1),
  ('40000000-0000-0000-0000-000000000004', 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df', 'Volt Fit Earbuds', 1),
  ('40000000-0000-0000-0000-000000000005', 'https://images.unsplash.com/photo-1542291026-7eec264c27ff', 'Volt Runner Sneakers', 1),
  ('40000000-0000-0000-0000-000000000006', 'https://images.unsplash.com/photo-1576566588028-4147f3842f27', 'Karma oversized tee', 1);

-- ── Variants + inventory ────────────────────────────────────────────────────

insert into public.product_variants (id, product_id, sku, attributes, price, quantity) values
  ('50000000-0000-0000-0000-000000000001', '40000000-0000-0000-0000-000000000001', 'ACME-X1-256-BLK', '{"color":"Black","storage":"256GB"}'::jsonb, 350000, 25),
  ('50000000-0000-0000-0000-000000000002', '40000000-0000-0000-0000-000000000001', 'ACME-X1-256-SLV', '{"color":"Silver","storage":"256GB"}'::jsonb, 350000, 10),
  ('50000000-0000-0000-0000-000000000003', '40000000-0000-0000-0000-000000000002', 'ACME-BP-100-BLK', '{"color":"Black"}'::jsonb, 85000, 40),
  ('50000000-0000-0000-0000-000000000004', '40000000-0000-0000-0000-000000000003', 'ACME-B14-512-GRY', '{"color":"Space Grey"}'::jsonb, 685000, 4),
  ('50000000-0000-0000-0000-000000000005', '40000000-0000-0000-0000-000000000004', 'VOLT-FE-100-BLK', '{"color":"Black"}'::jsonb, 32000, 60),
  ('50000000-0000-0000-0000-000000000006', '40000000-0000-0000-0000-000000000005', 'VOLT-RS-42-RED', '{"size":"42","color":"Red"}'::jsonb, 45000, 15),
  ('50000000-0000-0000-0000-000000000007', '40000000-0000-0000-0000-000000000006', 'KARMA-TEE-M-BLK', '{"size":"M","color":"Black"}'::jsonb, 12000, 80)
on conflict (id) do nothing;

insert into public.inventory (product_id, variant_id, quantity, reserved_quantity, reorder_level, sku) values
  ('40000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', 25, 0, 5, 'ACME-X1-256-BLK'),
  ('40000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000002', 10, 0, 5, 'ACME-X1-256-SLV'),
  ('40000000-0000-0000-0000-000000000002', '50000000-0000-0000-0000-000000000003', 40, 0, 8, 'ACME-BP-100-BLK'),
  ('40000000-0000-0000-0000-000000000003', '50000000-0000-0000-0000-000000000004', 4,  0, 2, 'ACME-B14-512-GRY'),
  ('40000000-0000-0000-0000-000000000004', '50000000-0000-0000-0000-000000000005', 60, 0, 10, 'VOLT-FE-100-BLK'),
  ('40000000-0000-0000-0000-000000000005', '50000000-0000-0000-0000-000000000006', 15, 0, 5, 'VOLT-RS-42-RED'),
  ('40000000-0000-0000-0000-000000000006', '50000000-0000-0000-0000-000000000007', 80, 0, 12, 'KARMA-TEE-M-BLK')
on conflict (product_id, variant_id) do nothing;

-- ── Addresses ───────────────────────────────────────────────────────────────

insert into public.addresses (user_id, first_name, last_name, line1, city, region, country, phone, is_default) values
  ('00000000-0000-0000-0000-000000000005', 'Fadwa', 'Kamdem', '12 Rue de la Poste, Akwa', 'Douala', 'Littoral', 'CM', '+237 6 0000 0005', true),
  ('00000000-0000-0000-0000-000000000006', 'Samuel', 'Essomba', '45 Avenue Kennedy', 'Yaoundé', 'Centre', 'CM', '+237 6 0000 0006', true);

-- ── Coupons ─────────────────────────────────────────────────────────────────

insert into public.coupons (id, store_id, code, type, value, min_order_amount, usage_limit, expires_at) values
  ('60000000-0000-0000-0000-000000000001', null, 'WELCOME10', 'PERCENTAGE', 10, 10000, 1000, now() + interval '90 days'),
  ('60000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000001', 'ACME500', 'FIXED', 5000, 50000, 500, now() + interval '30 days')
on conflict (id) do nothing;

-- ── Orders, items, payments, shipments ──────────────────────────────────────

insert into public.orders (id, user_id, order_number, status, subtotal, discount_amount, shipping_amount, tax_amount, total_amount, coupon_id, shipping_address, placed_at) values
  ('70000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000005', 'NX-2025-000001', 'DELIVERED', 350000, 0, 2000, 0, 352000, null,
   '{"first_name":"Fadwa","last_name":"Kamdem","line1":"12 Rue de la Poste, Akwa","city":"Douala","region":"Littoral","country":"CM"}'::jsonb,
   now() - interval '30 days'),
  ('70000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000006', 'NX-2025-000002', 'PAID', 85000, 0, 1500, 0, 86500, '60000000-0000-0000-0000-000000000001',
   '{"first_name":"Samuel","last_name":"Essomba","line1":"45 Avenue Kennedy","city":"Yaoundé","region":"Centre","country":"CM"}'::jsonb,
   now() - interval '2 days')
on conflict (order_number) do nothing;

insert into public.order_items (order_id, store_id, product_id, product_name, variant_id, variant_label, quantity, unit_price, line_total, status) values
  ('70000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001', '40000000-0000-0000-0000-000000000001', 'Aurora X1 Smartphone', '50000000-0000-0000-0000-000000000001', 'Black / 256GB', 1, 350000, 350000, 'DELIVERED'),
  ('70000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000001', '40000000-0000-0000-0000-000000000002', 'Aurora Beats Pro Headphones', '50000000-0000-0000-0000-000000000003', 'Black', 1, 85000, 85000, 'PROCESSING');

insert into public.payments (order_id, user_id, provider, method, amount, currency, status, provider_reference, paid_at) values
  ('70000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000005', 'FLUTTERWAVE', 'CARD', 352000, 'XAF', 'COMPLETED', 'fw_seed_000001', now() - interval '30 days'),
  ('70000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000006', 'FLUTTERWAVE', 'MOBILE_MONEY', 86500, 'XAF', 'COMPLETED', 'fw_seed_000002', now() - interval '2 days');

insert into public.shipments (order_id, carrier, tracking_number, status, shipped_at, delivered_at, address) values
  ('70000000-0000-0000-0000-000000000001', 'DHL', 'DHL-9846512', 'DELIVERED', now() - interval '28 days', now() - interval '25 days',
   '{"first_name":"Fadwa","last_name":"Kamdem","line1":"12 Rue de la Poste, Akwa","city":"Douala","country":"CM"}'::jsonb),
  ('70000000-0000-0000-0000-000000000002', 'DHL', 'DHL-9846533', 'LABEL_CREATED', null, null, null);

-- ── Reviews ─────────────────────────────────────────────────────────────────

insert into public.reviews (product_id, user_id, order_item_id, rating, title, comment, status, is_verified_purchase) values
  ('40000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000005', null, 5, 'Amazing phone', 'Battery life is incredible, camera is superb.', 'APPROVED', true),
  ('40000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000006', null, 4, 'Great sound', 'Very comfortable and the noise cancellation works well.', 'APPROVED', true);

-- ── Notifications ───────────────────────────────────────────────────────────

insert into public.notifications (user_id, type, title, body, is_read) values
  ('00000000-0000-0000-0000-000000000005', 'ORDER', 'Order delivered', 'Your order NX-2025-000001 has been delivered.', true),
  ('00000000-0000-0000-0000-000000000006', 'ORDER', 'Payment received', 'We received your payment for order NX-2025-000002.', false);
