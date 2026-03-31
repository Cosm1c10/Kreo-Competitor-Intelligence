# Roadmap: Kreo Competitor Intelligence

**Created:** 2026-03-31
**Core Value:** Give Kreo's product, marketing, and category teams a real-time, always-on view of the competitive landscape so every pricing, positioning, and launch decision is driven by actual market data rather than delayed manual checks or gut instinct.
**Milestone:** v1.0 — Full Platform

## Overview

The platform is built in three sequential builds. Build 1 (Phases 1–4) delivers the full automated intelligence engine: infrastructure, scraper, dashboard, and hardened alerting. Build 2 (Phase 5) adds on-demand live refresh so any user can force a re-scrape from the dashboard. Build 3 (Phase 6) wraps the Supabase data in an MCP server so Claude can answer natural-language competitive research questions directly.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [ ] **Phase 1: Infrastructure & Registry** - Railway services deployed, Supabase schema live, proxy verified, product registry populated
- [ ] **Phase 2: Scraper Core** - Automated 6-hour scraper running, capturing all fields, logging all outcomes
- [ ] **Phase 3: Dashboard** - All five dashboard views live, intelligence features surfaced to users
- [ ] **Phase 4: Alerting & Hardening** - Telegram alerts firing, all eight edge cases handled, system production-ready
- [ ] **Phase 5: On-Demand Refresh** - Express API live, dashboard refresh buttons wired, API key protected
- [ ] **Phase 6: MCP Server** - Six MCP tools available for Claude natural-language competitive research

---

## Phase Details

### Phase 1: Infrastructure & Registry
**Goal**: All Railway services are deployed and communicating, Supabase schema is live with correct indexes and RLS, proxies are verified, and the product registry is populated with Kreo and competitor products across all seven categories.
**Depends on**: Nothing (first phase)
**Requirements**: INFRA-01, INFRA-02, INFRA-03, INFRA-04, INFRA-05, REG-01, REG-02, REG-03, DATA-01, DATA-02, DATA-03, DATA-04
**Success Criteria** (what must be TRUE):
  1. A manual Firecrawl scrape request succeeds end-to-end through the Railway internal network, using a Webshare residential proxy IP
  2. The Supabase products, snapshots, scrape_logs, and scrape_cycles tables exist with correct columns, indexes, and RLS policies (anon key read-only)
  3. The product registry file lists Kreo own-brand and competitor products for all 7 categories; adding a new product requires only editing that file
  4. All secrets (Supabase keys, proxy credentials, Firecrawl API key) are set as Railway environment variables with zero hardcoded values in source
  5. The Supabase schema can accommodate 300 tracked products and their 90-day snapshot history within free-tier storage limits
**Plans**: 4 plans

Plans:
- [ ] 01-01: Railway project setup — provision all Phase 1 services (scraper, Firecrawl, Playwright, Redis), configure .railway.internal networking, set all env vars
- [ ] 01-02: Supabase schema — create products, snapshots, scrape_logs, scrape_cycles tables with indexes, RLS policies, and storage cleanup job scaffolding
- [ ] 01-03: Proxy & Firecrawl verification — configure Webshare residential proxies in Firecrawl, run manual test scrape, confirm proxy IP rotation
- [ ] 01-04: Product registry — define registry JSON schema, populate with Kreo own-brand and competitor products across all 7 categories

---

### Phase 2: Scraper Core
**Goal**: The scraper runs automatically every 6 hours, captures all required fields for every tracked product across Amazon India, Flipkart, and D2C sites using Firecrawl with Playwright fallback, and logs every outcome to Supabase.
**Depends on**: Phase 1
**Requirements**: SCRAP-01, SCRAP-02, SCRAP-03, SCRAP-04, SCRAP-05, SCRAP-06, SCRAP-07, SCRAP-08, SCRAP-09, SCRAP-10
**Success Criteria** (what must be TRUE):
  1. The scraper fires automatically every 6 hours via cron and completes a full cycle without manual trigger
  2. A snapshot row in Supabase contains all required fields (price, MRP, discount %, rating, review count, availability, title, seller, bestseller rank, top reviews, specs, promo badge) for a product that was successfully scraped
  3. When a Firecrawl scrape returns incomplete or zero-price data, the previous valid snapshot is preserved and the failure is logged — no overwrite occurs
  4. Every product-platform scrape attempt appears in scrape_logs with product ID, platform, timestamp, status, error message, and duration
  5. The full 300-product cycle completes within 3 hours
**Plans**: TBD

Plans:
- [ ] 02-01: Scheduler & cycle manager — cron setup, scrape_cycles tracking, mutex lock implementation (SCRAP-02, SCRAP-03, EDGE-01 scaffolding)
- [ ] 02-02: Category schemas & field capture — per-category strict JSON extraction schemas for all 7 categories covering all required fields (SCRAP-04, SCRAP-07)
- [ ] 02-03: Firecrawl + Playwright integration — request routing through Firecrawl, proxy rotation, Playwright headless fallback (SCRAP-01, SCRAP-05, SCRAP-06)
- [ ] 02-04: Storage, validation & logging — snapshot write logic, failed-scrape protection, data validation rules, scrape log writes (SCRAP-08, SCRAP-09, SCRAP-10)

---

### Phase 3: Dashboard
**Goal**: The React dashboard is deployed on Railway with all five views (overview, battlefield, product detail, comparison, health) live and populated with real scraped data, including own-brand vs competitor distinction, review intelligence, and positioning change flags.
**Depends on**: Phase 2
**Requirements**: DASH-01, DASH-02, DASH-03, DASH-04, DASH-05, DASH-06, INTEL-01, INTEL-02, INTEL-03, INTEL-04
**Success Criteria** (what must be TRUE):
  1. A category manager can open the overview page, filter by category or brand, and see current prices, ratings, and 7-day price deltas for all tracked products — page loads within 3 seconds
  2. The battlefield scatter plot renders all products in a selected category on a price-vs-rating chart with Kreo products in a distinct colour; hovering shows product name, brand, and prices
  3. A product detail page shows a 30-day multi-line price chart, 30-day rank chart, spec discrepancy highlights, and the top-review complaint/praise summary
  4. The comparison view renders a side-by-side spec and pricing table for any two or more selected products
  5. The health view shows the last 5 cycle statuses, 7-day platform success rates, top failing product-platform combos, Supabase storage usage, and any stuck cycles
**Plans**: TBD

Plans:
- [ ] 03-01: React app scaffold & overview view — Railway deploy, Supabase anon client, overview card grid with filters and stale indicators (DASH-01, INTEL-01)
- [ ] 03-02: Battlefield & comparison views — scatter plot component, comparison table, own/competitor colour coding (DASH-02, DASH-04)
- [ ] 03-03: Product detail view — price history chart, rank chart, spec section, review intelligence section, scrape log entries (DASH-03, INTEL-02, INTEL-03, INTEL-04)
- [ ] 03-04: Health view & performance hardening — health dashboard, performance targets (3s overview, 2s scatter, 5s detail), DASH-06 verification (DASH-05, DASH-06)
**UI hint**: yes

---

### Phase 4: Alerting & Hardening
**Goal**: All six Telegram alert types are firing correctly, all eight edge cases are handled in the scraper, and the system passes an end-to-end production readiness test covering data integrity, alert delivery, and storage management.
**Depends on**: Phase 2
**Requirements**: ALERT-01, ALERT-02, ALERT-03, ALERT-04, ALERT-05, ALERT-06, EDGE-01, EDGE-02, EDGE-03, EDGE-04, EDGE-05, EDGE-06, EDGE-07, EDGE-08
**Success Criteria** (what must be TRUE):
  1. After a completed scrape cycle, a Telegram message arrives with IST completion time, success/failure counts, platform breakdown, duration, and any anomalous prices
  2. A simulated price drop of >15% for a competitor product and a simulated Kreo rating drop of >0.2 stars each trigger an immediate Telegram alert with correct product and delta details
  3. A failed Firecrawl health check before a cycle triggers a Telegram alert and skips the cycle; a crash triggers an immediate exception alert
  4. Monday 9am IST delivers a weekly summary Telegram message with success rates, top 5 price movements, top 5 rank gains, Kreo rating changes, and Supabase storage usage
  5. The storage cleanup job deletes snapshots older than 90 days and logs older than 30 days, and sends an alert when storage exceeds 80% of the free-tier limit
  6. D2C prices deviating >200% from the Amazon/Flipkart median are marked with the low-confidence flag and do not generate price-drop alerts
**Plans**: TBD

Plans:
- [ ] 04-01: Telegram alerting — bot setup, all 6 alert types implemented and manually verified (ALERT-01 through ALERT-06, EDGE-06)
- [ ] 04-02: Edge case hardening — mutex lock, silent failure logging, proxy backoff, strict schema enforcement, cycle restart detection (EDGE-01, EDGE-02, EDGE-03, EDGE-05, EDGE-08)
- [ ] 04-03: Storage & sanity — automated weekly cleanup job, storage usage alerting, cross-platform sanity flag (EDGE-04, EDGE-07)

---

### Phase 5: On-Demand Refresh
**Goal**: An Express API service on Railway accepts a product ID and platform, triggers a live Firecrawl scrape using Phase 2 scraper modules, writes the result to Supabase, and returns within 15 seconds; the dashboard exposes per-card and detail-page refresh buttons protected by an API key.
**Depends on**: Phase 4
**Requirements**: OD-01, OD-02, OD-03
**Success Criteria** (what must be TRUE):
  1. Clicking a refresh button on a product card triggers a live rescrape; a per-card loading indicator appears while the request is in flight and the rest of the dashboard remains interactive
  2. The refreshed snapshot appears in the dashboard within 15 seconds of clicking refresh
  3. Direct requests to the on-demand API without the correct API key header receive a 401; the key is never visible in browser-accessible JavaScript
**Plans**: TBD

Plans:
- [ ] 05-01: Express API service — Railway service setup, product+platform endpoint, Phase 2 scraper module reuse, 15s timeout, API key middleware (OD-01, OD-03)
- [ ] 05-02: Dashboard refresh integration — per-card and detail-page refresh buttons, loading indicator, non-blocking UI wiring (OD-02)
**UI hint**: yes

---

### Phase 6: MCP Server
**Goal**: An MCP server on Railway exposes six tools that allow Claude to query the Supabase competitive intelligence database and trigger live scrapes using natural language, covering category state, spec comparison, review summaries, live pricing, promotion detection, and rank movement.
**Depends on**: Phase 5
**Requirements**: MCP-01, MCP-02, MCP-03, MCP-04, MCP-05, MCP-06, MCP-07
**Success Criteria** (what must be TRUE):
  1. Claude can ask "What are all current competitors in the mouse category?" and receive a structured response from the `get-category-competitors` tool with current prices, ratings, and availability
  2. Claude can ask for a spec comparison of two products and receive a structured side-by-side table via `compare-specs`
  3. Claude can request a review summary for a product+platform and receive structured complaint and praise themes via `summarise-reviews`
  4. Claude can trigger a live price check via `check-live-price` and receive current prices from a fresh Firecrawl scrape within 15 seconds
  5. Claude can detect active promotions in a category+platform via `detect-promotions` and retrieve 30-day rank history via `get-rank-movement`
**Plans**: TBD

Plans:
- [ ] 06-01: MCP server scaffold — Railway service, official Firecrawl MCP base, Supabase client wiring, authentication (MCP-01)
- [ ] 06-02: Read tools — `get-category-competitors`, `compare-specs`, `summarise-reviews`, `get-rank-movement` (MCP-02, MCP-03, MCP-04, MCP-07)
- [ ] 06-03: Action tools — `check-live-price` (reuses on-demand API), `detect-promotions` (MCP-05, MCP-06)

---

## Milestone Summary

| Phase | Name | Goal | Key Requirements |
|-------|------|------|-----------------|
| 1 | Infrastructure & Registry | Railway + Supabase foundation live, registry populated | INFRA-01–05, REG-01–03, DATA-01–04 |
| 2 | Scraper Core | Automated 6-hour scraper capturing all fields and logging all outcomes | SCRAP-01–10 |
| 3 | Dashboard | All five views live with intelligence features | DASH-01–06, INTEL-01–04 |
| 4 | Alerting & Hardening | Telegram alerts firing, all edge cases handled | ALERT-01–06, EDGE-01–08 |
| 5 | On-Demand Refresh | Live refresh API + dashboard buttons, API key protected | OD-01–03 |
| 6 | MCP Server | Six MCP tools for Claude natural-language research | MCP-01–07 |

## Requirements Coverage

All v1 requirements mapped:

- Phase 1: INFRA-01, INFRA-02, INFRA-03, INFRA-04, INFRA-05, REG-01, REG-02, REG-03, DATA-01, DATA-02, DATA-03, DATA-04
- Phase 2: SCRAP-01, SCRAP-02, SCRAP-03, SCRAP-04, SCRAP-05, SCRAP-06, SCRAP-07, SCRAP-08, SCRAP-09, SCRAP-10
- Phase 3: DASH-01, DASH-02, DASH-03, DASH-04, DASH-05, DASH-06, INTEL-01, INTEL-02, INTEL-03, INTEL-04
- Phase 4: ALERT-01, ALERT-02, ALERT-03, ALERT-04, ALERT-05, ALERT-06, EDGE-01, EDGE-02, EDGE-03, EDGE-04, EDGE-05, EDGE-06, EDGE-07, EDGE-08
- Phase 5: OD-01, OD-02, OD-03
- Phase 6: MCP-01, MCP-02, MCP-03, MCP-04, MCP-05, MCP-06, MCP-07

Unmapped: 0 ✓

Total: 51 requirements across 6 phases (44 v1 + 7 MCP from v2)

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 5 → 6

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Infrastructure & Registry | 0/4 | Not started | - |
| 2. Scraper Core | 0/4 | Not started | - |
| 3. Dashboard | 0/4 | Not started | - |
| 4. Alerting & Hardening | 0/3 | Not started | - |
| 5. On-Demand Refresh | 0/2 | Not started | - |
| 6. MCP Server | 0/3 | Not started | - |
