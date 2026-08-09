# Payments

NEXORA uses a provider-agnostic payment abstraction so that Flutterwave,
Stripe, or other providers can be integrated securely. Payment confirmation is
never faked and never derived from frontend input.

## Architecture

`src/lib/payments/` contains:

- `PaymentService` interface — the contract every provider implements:
  - `initializePayment(...)` — create a provider session/transaction.
  - `verifyWebhook(...)` — verify and parse a callback payload.
  - `verifyPayment(...)` — reconcile a payment against the provider.
  - `refundPayment(...)` — initiate a refund (where supported).
- Provider implementations, one per provider, kept behind the interface.

## Checkout flow

1. Validate order + inventory.
2. Recalculate all totals server-side (subtotal, discount, shipping, tax).
3. Create the order in `PENDING`/`PAYMENT_PENDING` state.
4. Reserve inventory.
5. Initialize the payment with the provider.
6. Redirect the customer into the provider flow (or embedded checkout).
7. Provider calls back / webhooks the application.
8. Server verifies the webhook signature and the payment status.
9. Order and `payments` rows are updated; inventory is settled.
10. Customer and seller are notified.

## Integrity rules

- **Webhook verification** — every callback must include a valid signature
  computed with `PAYMENT_WEBHOOK_SECRET`. Unverifiable payloads are rejected.
- **Idempotency** — a unique provider reference (transaction id) is stored
  with a unique constraint. Repeated callbacks update the same payment row
  instead of creating duplicates.
- **No client trust** — the client may report that a payment UI completed,
  but the order only advances to `PAID` after a verified webhook/reconciliation.

## Configuration

| Variable | Purpose |
| --- | --- |
| `PAYMENT_PROVIDER` | `flutterwave` or `stripe` |
| `PAYMENT_PUBLIC_KEY` | Provider public key |
| `PAYMENT_SECRET_KEY` | Provider secret key |
| `PAYMENT_WEBHOOK_SECRET` | Webhook signature secret |

Without a configured provider, checkout exposes a clearly isolated
"unconfigured provider" error — it never simulates success.

## Testing payments

- Unit tests cover pricing, webhook verification, and idempotency logic.
- Integration tests use provider sandboxes/CLI (e.g. Stripe CLI, Flutterwave
  test cards) — never fake confirmations.
