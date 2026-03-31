# Kreo Competitor Intelligence

## What This Is

Kreo Competitor Intelligence is an internal automated competitive monitoring platform that scrapes Amazon India, Flipkart, and D2C websites every 6 hours, storing time-series product data (pricing, ratings, reviews, specs, bestseller rank) across all major gaming peripheral categories. It surfaces this intelligence through a React dashboard and, in Phase 3, through a Model Context Protocol server connected to Claude for natural language competitive research queries.

## Core Value

Give Kreo's product, marketing, and category teams a real-time, always-on view of the competitive landscape so every pricing, positioning, and launch decision is driven by actual market data rather than delayed manual checks or gut instinct.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] Automated scraper running on 6-hour cycle across Amazon India, Flipkart, and D2C sites
- [ ] Coverage across all 7 categories: mice, keyboards, headsets, mousepads, webcams, microphones, controllers
- [ ] Firecrawl-based scraping with residential proxy rotation and Playwright headless browser fallback
- [ ] Supabase PostgreSQL storage with time-series snapshots per product per platform
- [ ] Category-specific strict JSON extraction schemas (no free-form AI prompts)
- [ ] React dashboard with overview, category battlefield, product detail, comparison, and health views
- [ ] Category battlefield scatter plot (price vs rating) for all tracked products
- [ ] 30-day price history and bestseller rank history charts
- [ ] Side-by-side spec comparison for any products
- [ ] Review sentiment summaries (recurring complaints and praise themes)
- [ ] Telegram alerting for cycle completion, failures, price drops >15%, Kreo rating drops >0.2 stars, weekly summary
- [ ] All 8 edge case handling strategies (mutex lock, silent failure logging, proxy backoff, storage cleanup, strict schema, infra alert verification, cross-platform sanity check, cycle restart detection)
- [ ] On-demand live refresh API (Phase 2) — re-scrape any product instantly from dashboard
- [ ] MCP server (Phase 3) — 6 tools enabling Claude natural language competitive research

### Out of Scope

- Automated repricing or any action-taking on any platform — intelligence only
- Integration with Kreo's internal operational systems (OMS, inventory, ERP)
- International platforms, Meesho, Snapdeal, or any non-India marketplace
- Bulk storage of full review text for all products (summaries and top reviews only)
- Dashboard authentication in Phase 1 (can be added later via Supabase Auth)
- First-party sales data from Kreo's own seller accounts (separate API integration, deferred)

## Context

- Kreo is a gaming peripheral brand operating in India's competitive gaming peripheral market
- Competitors shift prices daily, run flash sales, and update positioning — Kreo currently has no systematic monitoring
- The platform is for internal use by Category Managers, Marketing Lead, and Founders — non-technical users
- Tech stack is mandated by the PRD: Node.js (ESM) scraper, React dashboard, Supabase (PostgreSQL), Railway hosting, Firecrawl + Playwright + Redis scraping stack, Webshare residential proxies
- Claude Code is the primary development tool — all sessions reference PRD.md
- Target: up to 150–300 tracked products at launch, within Supabase free tier + Railway Hobby plan
- Cost ceiling: $60/month total (expected: $34–39/month)

## Constraints

- **Tech Stack**: Node.js ESM scraper, React frontend, Supabase PostgreSQL, Railway hosting — mandated by PRD
- **Scraping**: All scraping must go through Firecrawl — no direct HTTP requests to Amazon/Flipkart
- **Cost**: Total monthly infrastructure cost must not exceed $60 USD
- **Security**: Service role key never in frontend; anon key read-only via RLS; on-demand API behind API key header; all secrets in Railway env vars; all repos private
- **Performance**: Full 300-request scrape cycle within 3 hours; dashboard overview within 3s; on-demand refresh within 15s
- **Reliability**: Failed scrapes never overwrite valid data; 90%+ scrape success rate (7-day rolling); 95% data freshness under 8 hours

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Self-hosted Firecrawl (not cloud) | Fire-engine anti-bot bypass only in cloud; self-hosted uses puppeteer-extra stealth instead | — Pending |
| Strict JSON schema extraction per category | Free-form AI extraction produces inconsistent field names; strict schema enforces required fields | — Pending |
| Railway for all services | Single project with .railway.internal networking; Hobby plan sufficient for all 6 services | — Pending |
| Three-phase sequential build | MCP (Phase 3) is additive and can be deferred; dashboard (Phase 1) delivers core value immediately | — Pending |
| No dashboard auth in Phase 1 | Internal tool; auth adds complexity; Supabase RLS restricts to read-only for anon key | — Pending |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd:transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd:complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-03-31 after initialization from PRD.md*
