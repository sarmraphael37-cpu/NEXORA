# NEXORA Architecture

This document records the system architecture and the key engineering
decisions behind the NEXORA marketplace.

## 1. System overview

NEXORA is a server-rendered Next.js application backed by Supabase
(PostgreSQL + Auth + Storage + Realtime). It exposes three connected
experiences sharing one codebase and one database:

1. **Customer storefront** — `/` storefront pages.
2. **Seller portal** — `/seller/*`.
3. **Admin control center** — `/admin/*`.

plus a shared **AI intelligence layer** used across all three.

```
┌─────────────────────────────────────────────────────────┐
│                      Next.js 16 (App Router)            │
│  Server Components (default) · Server Actions · RSC     │
├────────────┬──────────────┬──────────────┬─────────────┤
│ Storefront │ Seller portal │ Admin center │ AI layer    │
├────────────┴──────────────┴──────────────┴─────────────┤
│  Services (business logic)  ·  Zod validation            │
│  Auth guards · Server-side authorization                 │
├─────────────────────────────────────────────────────────┤
│        Supabase (PostgreSQL + RLS + Auth + Storage)     │
└─────────────────────────────────────────────────────────┘
```

## 2. Rendering model

- **Server Components by default.** Pages fetch and render on the server;
  client components are used only where interaction is required.
- **Server Actions** handle mutations. All critical operations are
  re-validated server-side regardless of client state.
- **Caching:** catalog data is cached with short, explicit lifetimes;
  user-scoped data (cart, orders) is always dynamic.
- **Async request APIs:** `params`, `searchParams`, `cookies()`, `headers()`
  are Promises in Next 16 and are always `await`-ed.

## 3. Layering rules

1. **UI layer** (`app/`, `components/`) — rendering, interaction, validation
   feedback. No business logic, no direct service-role access.
2. **Feature layer** (`features/`) — feature-scoped components, hooks,
   queries, and actions.
3. **Service layer** (`services/`) — pure business logic: pricing, inventory,
   order state machines, coupons, payouts. Never imports UI.
4. **Access layer** (`lib/supabase/`) — three clients:
   - `client.ts` — browser, anon key + user session.
   - `server.ts` — server components/actions, request-scoped session.
   - `admin.ts` — service-role (server-only), used only inside secure
     server code after explicit authorization.
5. **Config** (`config/`) — validated environment access.

## 4. Authorization model (three layers)

1. **Frontend guards** — role-based routing and UI (UX only, not security).
2. **Server-side authorization** — every sensitive Server Action / Route
   Handler re-checks the authenticated user and the ownership of resources.
3. **Row Level Security** — PostgreSQL policies restrict every user-sensitive
   table to `auth.uid()`.

Privileged operations that legitimately require elevated access (e.g. admin
service-role queries, payout settlement) are isolated in secure server-side
modules and never expose service-role capability to the client.

## 5. Money handling

- Prices are stored as integers in the marketplace currency (no floats).
- The client never supplies prices or totals for sensitive operations.
- The server recalculates subtotal, discount, shipping, tax, and total at
  order creation from the database.
- Payment confirmations only ever come from verified provider webhooks.

## 6. Payments

`src/lib/payments/` defines a provider-agnostic `PaymentService` with
implementations for each provider. The flow is:

validate order → validate inventory → recalculate totals → create pending
order → initialize payment → provider flow → **verified webhook** → mark paid →
reserve/settle inventory → notify customer.

Webhooks are verified with provider secrets and operations are idempotent.

## 7. AI layer

`src/lib/ai/` and `src/features/ai/`:

- All AI calls are server-side; keys live in `SUPABASE_*`-style server env
  vars only (`AI_API_KEY`).
- The assistant grounds answers in catalog/order data fetched from the
  database; it is explicitly instructed never to invent prices, specs, stock,
  or seller facts.
- Unavailable information is surfaced honestly.

## 8. Validation & errors

- Zod schemas in `src/schemas/` validate all inputs (types, required fields,
  prices, quantities, IDs, permissions, state transitions).
- `src/lib/errors.ts` defines `AppError` with safe user-facing messages,
  machine `code`, HTTP `status`, and optional `fieldErrors`. Raw technical
  errors are never rendered; they are logged server-side.

## 9. State machines

Order and payout state transitions are modeled as explicit, validated state
machines in the service layer to prevent invalid transitions (e.g. shipping a
cancelled order).

## 10. Design system

- Semantic tokens defined in `src/app/globals.css` (background, foreground,
  primary, accent, muted, success, warning, info, chart, sidebar, radii).
- shadcn/ui components on Base UI, Lucide icons, Geist (sans) + Fraunces
  (display) typography.
- Consistent `container-px` layout container, shared `PageHeader`, `EmptyState`
  and skeleton loading primitives.

## 11. Key architectural decisions (ADRs)

### ADR-001: Supabase over self-hosted Postgres
Managed auth, storage, realtime, and RLS reduce operational surface for a
marketplace and match the deployment target (Vercel + Supabase).

### ADR-002: Service-role access is isolated
Only `lib/supabase/admin.ts` may use the service role, it is server-only, and
it is never used to serve data without an explicit authorization check.

### ADR-003: Server-rendered catalog with short cache lifetimes
Product/category data is safe to cache briefly (5m) to keep the storefront
fast while seller edits propagate quickly.

### ADR-004: Payment success is only ever set by verified webhooks
No frontend input can mark an order paid. Webhook handlers verify signatures
and are idempotent via unique provider reference constraints.

### ADR-005: Business logic lives in the service layer
UI never computes prices/totals for persistence; services own pricing,
inventory, and order transitions, making them unit-testable.

## 12. Directory map

| Path | Responsibility |
| --- | --- |
| `src/app` | Routes: storefront, `/seller/*`, `/admin/*` |
| `src/components/ui` | shadcn/ui primitives |
| `src/components/layout` | Header, footer, shell |
| `src/components/shared` | PageHeader, EmptyState, etc. |
| `src/components/brand` | Logo and brand marks |
| `src/features` | Feature-scoped modules |
| `src/services` | Business logic |
| `src/lib/supabase` | Supabase clients |
| `src/lib/security` | Auth/authorization helpers |
| `src/lib/payments` | Payment abstraction |
| `src/lib/ai` | AI provider + grounding |
| `src/schemas` | Zod schemas |
| `src/types` | Shared domain/database types |
| `src/hooks` | Shared hooks |
| `src/config` | env + site configuration |
| `src/providers` | React providers |
| `supabase/migrations` | SQL migrations |
