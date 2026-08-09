# Testing

Testing runs continuously as features are built. A module is only considered
complete when its workflow works end-to-end.

## Stack

- **Unit:** Vitest (jsdom environment).
- **Integration:** Vitest against service layer + Supabase (local or test
  project).
- **E2E:** Playwright against a running dev/build (added in the relevant
  phase).

Run:

```bash
npm run test:run    # unit + integration once
npm test            # watch mode
```

## What is tested

### Unit
- Validation schemas (`src/schemas/**`)
- Pricing, discounts, coupon math
- Cart and tax calculations
- Inventory calculations (available = on-hand − reserved)
- Order state machine transitions
- Formatting and utility helpers

### Integration
- Authentication (register, verify, login, reset, session)
- Product creation & authorization (seller scoping)
- Cart → checkout → order creation
- Payment verification & webhook idempotency
- Coupon application guards
- Seller/admin authorization boundaries

### E2E journeys
- Customer: register → login → browse → product → cart → checkout → order.
- Seller: register → verification → product → inventory → order.
- Admin: login → seller approval → product moderation → order management.

## Coverage targets
Core services and schemas target > 80% coverage. UI coverage is selective.

## Quality gate

`npm run check` (lint + typecheck) and `npm run test:run` must pass before a
phase is declared complete.
