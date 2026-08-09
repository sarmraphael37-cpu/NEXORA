# NEXORA — AI-Powered Premium E-Commerce Marketplace

> A smarter way to discover, compare, and buy products online.

NEXORA is a production-oriented, multi-vendor e-commerce marketplace with a
premium customer storefront, a professional seller portal, an enterprise admin
control center, and an AI intelligence layer grounded in real platform data.

## Stack

- **Frontend:** Next.js 16 (App Router, Turbopack), React 19, TypeScript, Tailwind CSS v4, shadcn/ui (Base UI), Framer Motion, React Hook Form, Zod, TanStack Query
- **Backend:** Supabase (PostgreSQL, Auth, Storage, Realtime), Row Level Security, server-side services
- **Payments:** Provider abstraction (Flutterwave / Stripe ready), secure webhooks, no fake confirmations
- **AI:** Server-side integration only — API keys never reach the browser
- **Deployment:** Vercel

## Project structure

```
src/
├── app/            # App Router pages & route groups (storefront, seller, admin)
├── components/     # Reusable UI (shadcn) + layout + shared components
├── features/       # Feature-scoped modules (auth, products, cart, checkout, orders, sellers, admin, ai)
├── lib/            # supabase clients, security, payments, ai, format, errors
├── services/       # Business logic service layer
├── schemas/        # Zod validation schemas
├── types/          # Domain + database types
├── hooks/          # Shared React hooks
├── utils/          # Pure utility functions
├── config/         # Environment + site configuration
└── providers/      # React providers (theme, query)
```

## Getting started

Prerequisites: Node.js ≥ 20.9, npm.

```bash
npm install
cp .env.example .env.local   # then fill in values
npm run dev
```

Open http://localhost:3000.

### Environment

Copy `.env.example` to `.env.local` and configure:

| Variable | Required | Notes |
| --- | --- | --- |
| `NEXT_PUBLIC_SUPABASE_URL` | yes | Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | yes | Public anon key |
| `SUPABASE_SERVICE_ROLE_KEY` | yes (server) | **Server only — never expose** |
| `AI_API_KEY` | for AI | Server only |
| `PAYMENT_PUBLIC_KEY` / `PAYMENT_SECRET_KEY` | for payments | Server only |

See [ENVIRONMENT.md](./ENVIRONMENT.md).

## Scripts

| Script | Purpose |
| --- | --- |
| `npm run dev` | Start dev server (Turbopack) |
| `npm run build` | Production build |
| `npm run start` | Start production server |
| `npm run lint` | ESLint |
| `npm run typecheck` | TypeScript check (`tsc --noEmit`) |
| `npm run check` | Lint + typecheck |
| `npm test` | Run tests (watch) |
| `npm run test:run` | Run tests once |

## Roles

`CUSTOMER`, `SELLER`, `ADMIN`, `SUPER_ADMIN` — authorization is enforced at
three layers: frontend guards, server-side authorization, and PostgreSQL RLS.

## Documentation

- [ARCHITECTURE.md](./ARCHITECTURE.md) — system design and decisions
- [DATABASE.md](./DATABASE.md) — schema, migrations, RLS
- [SECURITY.md](./SECURITY.md) — security model
- [AI.md](./AI.md) — AI capabilities and grounding
- [PAYMENTS.md](./PAYMENTS.md) — payment architecture and webhooks
- [TESTING.md](./TESTING.md) — test strategy
- [DEPLOYMENT.md](./DEPLOYMENT.md) — production deployment to Vercel
- [ENVIRONMENT.md](./ENVIRONMENT.md) — environment variables

## License

Proprietary. © NEXORA Technologies.
