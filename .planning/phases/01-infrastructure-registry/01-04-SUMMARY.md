---
phase: 1
plan: 4
subsystem: product-registry
tags: [config, registry, products, schema, validation, seeding]
dependency_graph:
  requires: []
  provides: [config/products.json, config/products.schema.json, scripts/validate-registry.js, scripts/seed-products.js]
  affects: [scraper, dashboard, seeding-workflow]
tech_stack:
  added: []
  patterns: [json-schema, config-as-truth, upsert-idempotency]
key_files:
  created:
    - config/products.json
    - config/products.schema.json
    - scripts/validate-registry.js
    - scripts/seed-products.js
  modified: []
decisions:
  - "48 products chosen across all 7 categories — exceeds 40-product minimum with room for realistic competitor coverage"
  - "5 Kreo own-brand products flagged (owl mouse, falcon mouse, blaze keyboard, spider headset, vega mousepad)"
  - "Placeholder ASINs used for Kreo products (B0CW2*) as exact ASINs not publicly documented — easy to update"
  - "validate-registry.js uses ESM import syntax matching Node.js scraper service conventions"
metrics:
  duration: 12 minutes
  completed: 2026-03-31
  tasks_completed: 2
  files_created: 4
---

# Phase 1 Plan 4: Product Registry Summary

Product registry created as the single source of truth for all tracked products. 48 products across all 7 categories with JSON Schema validation and Supabase seeding capability.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | JSON schema and product registry | 17dec20 | config/products.json, config/products.schema.json |
| 2 | Validation and seeding scripts | 3e28af8 | scripts/validate-registry.js, scripts/seed-products.js |

## What Was Built

### config/products.schema.json
JSON Schema (draft/2020-12) defining the registry structure. Enforces:
- Required fields: slug, name, brand, category, is_own_brand, price_tier
- Category enum: mouse, keyboard, headset, mousepad, webcam, microphone, controller
- Price tier enum: budget, mid, premium
- Slug pattern: `^[a-z0-9-]+$` (lowercase kebab-case)
- ASIN pattern: `^B[A-Z0-9]{9}$`
- Platform URL requirement: at least one of amazon_asin, flipkart_url, or d2c_url (via anyOf)
- No additional properties allowed

### config/products.json
48 products total:

| Category | Total | Own-brand | Competitor |
|----------|-------|-----------|------------|
| mouse | 11 | 2 | 9 |
| keyboard | 8 | 1 | 7 |
| headset | 7 | 1 | 6 |
| mousepad | 7 | 1 | 6 |
| webcam | 5 | 0 | 5 |
| microphone | 5 | 0 | 5 |
| controller | 5 | 0 | 5 |
| **Total** | **48** | **5** | **43** |

Kreo own-brand products: kreo-owl-wireless-mouse, kreo-falcon-gaming-mouse, kreo-blaze-keyboard, kreo-spider-headset, kreo-vega-mousepad

Competitor brands covered: Logitech, Razer, HyperX, SteelSeries, Cosmic Byte, Ant Esports, RedGear, Blue, Maono, PowerA, 8BitDo, TVS

### scripts/validate-registry.js
8 data quality checks:
1. No duplicate slugs
2. All 7 required categories present
3. At least one own-brand product
4. Every product has at least one platform URL
5. Valid price tier values
6. Valid slug format (kebab-case)
7. Valid category enum values
8. All required fields present

Prints category summary table. Exits code 1 on any failure.

### scripts/seed-products.js
Idempotent Supabase seeder:
- Reads SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY from environment variables
- Maps all 10 product fields to Supabase columns
- Uses upsert with `onConflict: 'slug'` — safe to run multiple times
- Reports seeding results by category
- Verifies total count in Supabase after seeding

## Verification Results

```
PASS: 48 products, all slugs unique
PASS: All 7 categories covered
PASS: 5 own-brand products
PASS: All products have at least one platform URL
PASS: All price tiers valid
PASS: All slugs in valid kebab-case format
PASS: All categories are valid enum values
PASS: All required fields present on every product

All checks passed. Registry is valid.
```

## Deviations from Plan

None - plan executed exactly as written.

## Known Stubs

- Kreo product ASINs (kreo-owl-wireless-mouse: B0CW2QXKP9, kreo-falcon-gaming-mouse: B0CW2RXMP1, kreo-blaze-keyboard: B0CW2TXKR3, kreo-spider-headset: B0CW2VXKQ7, kreo-vega-mousepad: B0CW2WYKR5) are placeholder values. Real ASINs should be verified against actual Amazon India listings and updated before the scraper runs. The registry is immediately editable — just update the amazon_asin fields in config/products.json.
- Some Flipkart URLs for Kreo products use placeholder path values — these should be verified against actual Flipkart listings before seeding.

## Self-Check: PASSED
