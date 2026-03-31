# Requirements: Kreo Competitor Intelligence

**Defined:** 2026-03-31
**Core Value:** Give Kreo a real-time, always-on view of the competitive landscape so every pricing, positioning, and launch decision is driven by actual market data

## v1 Requirements

### Infrastructure

- [ ] **INFRA-01**: All Phase 1 Railway services (scraper, Firecrawl, Playwright, Redis) deployed and communicating via .railway.internal
- [x] **INFRA-02**: Supabase project configured with products, snapshots, scrape_logs, and scrape_cycles tables with correct indexes and RLS policies
- [ ] **INFRA-03**: Webshare residential proxy configured and verified working with Firecrawl
- [ ] **INFRA-04**: Firecrawl verified working via manual test scrape request
- [ ] **INFRA-05**: All secrets stored in Railway environment variables — none hardcoded in source files

### Product Registry

- [ ] **REG-01**: Product registry config file containing all tracked products with unique internal ID, human-readable name, brand, category, own-brand/competitor flag, price tier, and platform URLs
- [ ] **REG-02**: Adding a new product requires only editing the registry file — no schema changes, no code changes
- [ ] **REG-03**: Initial registry populated with Kreo own-brand products and direct competitors across all 7 categories

### Scraper Core

- [ ] **SCRAP-01**: Node.js ESM scraper sends all requests through Firecrawl — no direct HTTP to Amazon/Flipkart/D2C
- [ ] **SCRAP-02**: Scraper runs automatically every 6 hours via cron without manual trigger
- [ ] **SCRAP-03**: Mutex lock prevents overlapping scrape cycles
- [ ] **SCRAP-04**: Per-category strict JSON extraction schemas (not free-form) with required field enforcement
- [ ] **SCRAP-05**: Firecrawl routes all requests through Webshare residential proxies with IP rotation
- [ ] **SCRAP-06**: Playwright headless browser fallback for JavaScript-rendered pages (30-40% of Amazon pages)
- [ ] **SCRAP-07**: Scraper captures: price, MRP, discount %, rating, review count, availability, title, seller, bestseller rank, top 10 recent reviews, top 10 helpful reviews, all technical specs, promotional badge text
- [ ] **SCRAP-08**: Failed scrapes never overwrite previous valid snapshots
- [ ] **SCRAP-09**: Every scrape attempt logged with product ID, platform, timestamp, status, error message, duration
- [ ] **SCRAP-10**: Data validation rejects zero prices, null required fields, prices deviating >200% from platform median

### Edge Case Handling

- [ ] **EDGE-01**: Mutex lock — skip new cycle trigger if previous cycle still running, log warning
- [ ] **EDGE-02**: Silent failure prevention — every individual product-platform outcome logged; cycle success does not mask individual failures
- [ ] **EDGE-03**: Proxy backoff — exponential backoff with minimum 30-second wait after 403; per-platform proxy endpoint separation
- [ ] **EDGE-04**: Storage cleanup — automated weekly job deletes snapshots >90 days, logs >30 days; alert when storage >80% of free tier
- [ ] **EDGE-05**: Strict schema — missing required fields treated as failed scrape, not partial success
- [ ] **EDGE-06**: Alert verification — Telegram alerting tested and confirmed before system considered production-ready
- [ ] **EDGE-07**: Cross-platform sanity — D2C prices deviating >200% from Amazon/Flipkart median flagged as low-confidence
- [ ] **EDGE-08**: Cycle restart detection — scrape_cycles table tracks start/end; cycles stuck >3 hours flagged in health view

### Data Storage

- [x] **DATA-01**: Every snapshot stores: product ID, platform, UTC timestamp, title, price (INR), MRP, discount %, rating, review count, availability, bestseller rank, specs (JSONB), top reviews (JSONB), full URL, seller, promo badge, low-confidence flag
- [x] **DATA-02**: Scrape log stores: product ID, platform, timestamp, status, error message, duration ms
- [x] **DATA-03**: Product registry rows are permanent; snapshots >90 days deleted weekly; logs >30 days deleted weekly
- [x] **DATA-04**: Platform supports tracking up to 300 products without architectural changes

### Alerting

- [ ] **ALERT-01**: Telegram alert after every completed scrape cycle (completion time IST, success/failure counts, platform breakdown, duration, anomalous prices)
- [ ] **ALERT-02**: Telegram alert immediately on unhandled exception crash
- [ ] **ALERT-03**: Telegram alert when competitor drops price >15% vs previous snapshot (product, platform, old price, new price)
- [ ] **ALERT-04**: Telegram alert when any Kreo own-brand product rating drops >0.2 stars from previous measurement
- [ ] **ALERT-05**: Telegram alert when pre-cycle Firecrawl health check fails (cycle skipped)
- [ ] **ALERT-06**: Weekly Monday 9am IST summary alert (success rates by platform, top 5 price movements, top 5 rank gains, Kreo rating changes, Supabase storage usage)

### Dashboard

- [ ] **DASH-01**: Overview page — filterable card grid (by category, brand, own/competitor, price tier, availability); each card shows name, brand, category badge, prices per platform with lowest highlighted, rating, review count, stock status, 7-day price delta, freshness timestamp; stale indicator for data >12 hours old
- [ ] **DASH-02**: Category battlefield view — scatter plot of all products in selected category on price (x) vs rating (y) axes; Kreo products in distinct colour; hover shows product name, brand, prices
- [ ] **DASH-03**: Product detail page — 30-day price chart (multi-line per platform), positioning section with title change history, spec section with cross-platform discrepancy highlighting, review intelligence section (complaint/praise summaries + raw top reviews), 30-day rank chart, last 20 scrape log entries
- [ ] **DASH-04**: Comparison view — side-by-side spec and pricing comparison for 2+ selected products
- [ ] **DASH-05**: Health view — last 5 cycle statuses, 7-day success rate by platform, top 10 failing product-platform combos, Supabase storage usage, stuck cycle detection
- [ ] **DASH-06**: Dashboard available at least 99% of the time; overview page loads meaningful content within 3 seconds on 4G; battlefield scatter renders within 2 seconds; product detail loads within 5 seconds

### Intelligence Features

- [ ] **INTEL-01**: All tracked products flagged as own-brand or competitor; all dashboard views reflect this distinction
- [ ] **INTEL-02**: Kreo own-brand products additionally checked for spec discrepancies across platforms and price inconsistencies
- [ ] **INTEL-03**: Positioning change detection — flag when competitor product title or primary positioning language changes between cycles
- [ ] **INTEL-04**: Review intelligence — structured summary of recurring complaints and praise points per product

## v2 Requirements

### Phase 5 — On-Demand Refresh

- **OD-01**: Express API service on Railway accepting product ID + platform, triggering live Firecrawl scrape, writing to Supabase, returning success within 15 seconds
- **OD-02**: Dashboard refresh button on each product card and detail page showing per-card loading indicator without blocking rest of dashboard
- **OD-03**: On-demand API protected by API key header injected as build-time environment variable, never in browser-accessible JS

### Phase 6 — MCP Server

- **MCP-01**: MCP server on Railway (sixth service) built on official Firecrawl MCP server base
- **MCP-02**: `get-category-competitors` tool — returns current state of all products in a category
- **MCP-03**: `compare-specs` tool — structured side-by-side spec comparison for 2+ products
- **MCP-04**: `summarise-reviews` tool — structured complaint/praise summary for a product+platform
- **MCP-05**: `check-live-price` tool — triggers fresh Firecrawl scrape, returns current prices
- **MCP-06**: `detect-promotions` tool — scans for active promo badges and price drops in a category+platform
- **MCP-07**: `get-rank-movement` tool — returns 30-day bestseller rank history

## Out of Scope

| Feature | Reason |
|---------|--------|
| Automated repricing or any action-taking on platforms | Intelligence-only platform by design |
| OMS/inventory/ERP integration | Out of scope for v1; separate project if needed |
| International marketplaces, Meesho, Snapdeal | India-first; v1 covers Amazon India + Flipkart + D2C only |
| Full review text storage for all products | Storage cost; top reviews + summaries provide equivalent intelligence |
| Dashboard authentication (Phase 1) | Internal tool; Supabase RLS provides read-only protection; auth deferred |
| First-party Kreo seller account data | Requires separate API integration; deferred |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| INFRA-01 | Phase 1 — Infrastructure & Registry | Pending |
| INFRA-02 | Phase 1 — Infrastructure & Registry | Complete |
| INFRA-03 | Phase 1 — Infrastructure & Registry | Pending |
| INFRA-04 | Phase 1 — Infrastructure & Registry | Pending |
| INFRA-05 | Phase 1 — Infrastructure & Registry | Pending |
| REG-01 | Phase 1 — Infrastructure & Registry | Pending |
| REG-02 | Phase 1 — Infrastructure & Registry | Pending |
| REG-03 | Phase 1 — Infrastructure & Registry | Pending |
| DATA-01 | Phase 1 — Infrastructure & Registry | Complete |
| DATA-02 | Phase 1 — Infrastructure & Registry | Complete |
| DATA-03 | Phase 1 — Infrastructure & Registry | Complete |
| DATA-04 | Phase 1 — Infrastructure & Registry | Complete |
| SCRAP-01 | Phase 2 — Scraper Core | Pending |
| SCRAP-02 | Phase 2 — Scraper Core | Pending |
| SCRAP-03 | Phase 2 — Scraper Core | Pending |
| SCRAP-04 | Phase 2 — Scraper Core | Pending |
| SCRAP-05 | Phase 2 — Scraper Core | Pending |
| SCRAP-06 | Phase 2 — Scraper Core | Pending |
| SCRAP-07 | Phase 2 — Scraper Core | Pending |
| SCRAP-08 | Phase 2 — Scraper Core | Pending |
| SCRAP-09 | Phase 2 — Scraper Core | Pending |
| SCRAP-10 | Phase 2 — Scraper Core | Pending |
| DASH-01 | Phase 3 — Dashboard | Pending |
| DASH-02 | Phase 3 — Dashboard | Pending |
| DASH-03 | Phase 3 — Dashboard | Pending |
| DASH-04 | Phase 3 — Dashboard | Pending |
| DASH-05 | Phase 3 — Dashboard | Pending |
| DASH-06 | Phase 3 — Dashboard | Pending |
| INTEL-01 | Phase 3 — Dashboard | Pending |
| INTEL-02 | Phase 3 — Dashboard | Pending |
| INTEL-03 | Phase 3 — Dashboard | Pending |
| INTEL-04 | Phase 3 — Dashboard | Pending |
| ALERT-01 | Phase 4 — Alerting & Hardening | Pending |
| ALERT-02 | Phase 4 — Alerting & Hardening | Pending |
| ALERT-03 | Phase 4 — Alerting & Hardening | Pending |
| ALERT-04 | Phase 4 — Alerting & Hardening | Pending |
| ALERT-05 | Phase 4 — Alerting & Hardening | Pending |
| ALERT-06 | Phase 4 — Alerting & Hardening | Pending |
| EDGE-01 | Phase 4 — Alerting & Hardening | Pending |
| EDGE-02 | Phase 4 — Alerting & Hardening | Pending |
| EDGE-03 | Phase 4 — Alerting & Hardening | Pending |
| EDGE-04 | Phase 4 — Alerting & Hardening | Pending |
| EDGE-05 | Phase 4 — Alerting & Hardening | Pending |
| EDGE-06 | Phase 4 — Alerting & Hardening | Pending |
| EDGE-07 | Phase 4 — Alerting & Hardening | Pending |
| EDGE-08 | Phase 4 — Alerting & Hardening | Pending |
| OD-01 | Phase 5 — On-Demand Refresh | Pending |
| OD-02 | Phase 5 — On-Demand Refresh | Pending |
| OD-03 | Phase 5 — On-Demand Refresh | Pending |
| MCP-01 | Phase 6 — MCP Server | Pending |
| MCP-02 | Phase 6 — MCP Server | Pending |
| MCP-03 | Phase 6 — MCP Server | Pending |
| MCP-04 | Phase 6 — MCP Server | Pending |
| MCP-05 | Phase 6 — MCP Server | Pending |
| MCP-06 | Phase 6 — MCP Server | Pending |
| MCP-07 | Phase 6 — MCP Server | Pending |

**Coverage:**
- Total requirements: 51 (44 v1 + 7 MCP/OD)
- Mapped to phases: 51
- Unmapped: 0 ✓

---
*Requirements defined: 2026-03-31*
*Last updated: 2026-03-31 — traceability updated to reflect 6-phase ROADMAP.md structure*
