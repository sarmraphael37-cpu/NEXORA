# Database

NEXORA uses PostgreSQL via Supabase. The schema is defined exclusively through
versioned SQL migrations in `supabase/migrations/` and is applied with the
Supabase CLI. Manually editing a live database is prohibited.

## Core tables

| Table | Purpose |
| --- | --- |
| `profiles` | Extended user profile data (mirrors `auth.users`) |
| `user_roles` | Role membership (`CUSTOMER`, `SELLER`, `ADMIN`, `SUPER_ADMIN`) |
| `stores` | Seller stores and verification state |
| `store_members` | Store staff/ownership mapping |
| `categories` | Category tree (self-referencing `parent_id`) |
| `brands` | Product brands |
| `products` | Catalog products (price, status, SEO) |
| `product_images` | Product media |
| `product_variants` | Variants (color/size/etc.) with SKU, price, stock |
| `product_attributes` | Key-value attributes (specs, filterable flags) |
| `inventory` | Stock per product/variant |
| `inventory_movements` | Audit trail of stock changes |
| `carts` / `cart_items` | Persistent shopping carts |
| `wishlists` / `wishlist_items` | Wishlists |
| `addresses` | Customer addresses |
| `orders` / `order_items` | Orders and line items |
| `order_status_history` | Order state transition log |
| `payments` / `payment_transactions` | Payment attempts and provider transactions |
| `shipments` | Shipping/tracking info |
| `reviews` / `review_images` | Product reviews |
| `coupons` / `coupon_usage` | Promotions and usage records |
| `notifications` | In-app notifications |
| `support_tickets` / `support_messages` | Customer support |
| `ai_conversations` / `ai_messages` | AI assistant conversations |
| `product_recommendations` | Stored/personalized recommendations |
| `user_activity` | Event log for personalization |
| `seller_payouts` | Payout ledger |
| `audit_logs` | Sensitive admin action audit |

## Migrations

Migrations are applied in filename order:

```bash
supabase link --project-ref <ref>
supabase db push
```

For local development:

```bash
supabase start
supabase db reset   # applies migrations + seed
```

## Row Level Security

RLS is enabled on every user-sensitive table. Policy pattern:

- **Owned rows** (`profiles`, `addresses`, `carts`, `wishlists`, `orders`,
  `reviews`, `notifications`, `ai_conversations`, `support_tickets`):
  `using (user_id = auth.uid())`.
- **Store-owned rows** (`products`, `inventory`, etc.): joined through the
  seller's store and their `store_members` membership.
- **Public catalog reads**: read-only policy for `ACTIVE` products,
  categories, and brands.
- **Admins** are granted scoped policies via their role in `user_roles`.
- The `SUPER_ADMIN` role has unrestricted administrative capability through
  server-side code using `lib/supabase/admin.ts` — never via a broad public
  policy.

## Money

Monetary columns are integers (no floating point) in the marketplace
currency. All totals are computed server-side at order creation.

## Seeding

Development seed data lives in `supabase/seed/` and is marked as development
data. It includes an admin, a seller, a customer, categories, brands,
products, variants, inventory, sample orders, reviews, and coupons. Seed
credentials are dev-only and must not be deployed to production.
