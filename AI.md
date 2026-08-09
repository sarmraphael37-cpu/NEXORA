# AI

NEXORA ships an AI layer that must be genuinely useful and **grounded in real
platform data** — never inventing facts.

## Principles

1. **Server-side only.** All AI calls happen in Server Actions / Route
   Handlers. `AI_API_KEY` is a server environment variable and is never
   exposed to the browser.
2. **Grounded responses.** The assistant only talks about data retrieved from
   the database: products, prices, stock, discounts, ratings, seller
   information, shipping settings. When information is unavailable it says so
   explicitly.
3. **No fabrication.** The system prompt and tool layer prohibit inventing
   specifications, prices, stock levels, shipping times, warranties, or
   reviews.
4. **Privacy.** Personal data is not used to generate public-facing content;
   personalization uses behavioral signals (views, searches, purchases,
   wishlist) and is explainable.

## Capabilities

- **AI product assistant** (homepage, product pages, search, customer
  dashboard): suitability, pros/cons, comparisons, budget advice, product
  choice — grounded in catalog data.
- **Smart search understanding**: intent parsing ("laptop for programming
  under 500,000 FCFA") extracts category, budget, and use-case to build real
  queries against the database. Recommendations only reference products that
  exist.
- **Review intelligence**: summarizes the actual text of approved reviews
  into "customers say" themes (positive / concerns). Sentiment is derived
  from real review content.
- **Personalization**: recommendations based on browsing, purchases, wishlist,
  search behavior, product similarity, and trending products, with
  explanations such as "Recommended because you recently viewed gaming
  laptops."

## Architecture

```
src/features/ai/        # UI: assistant widget, conversation, comparison
src/lib/ai/             # ai provider client (server-only), grounding helpers
src/services/ai/        # conversation persistence + retrieval for grounding
src/schemas/ai/         # validation of prompts/messages
```

- `lib/ai/provider.ts` wraps the provider SDK; `AI_API_KEY` is read here.
- `lib/ai/grounding.ts` builds context from the database and constrains the
  model's scope.
- Conversations persist in `ai_conversations` / `ai_messages` and are RLS
  protected per user.

## Configuration

| Variable | Purpose |
| --- | --- |
| `AI_API_KEY` | Provider API key (server only) |

Without a key, AI features render a clear "assistant unavailable" state
rather than fake responses.
