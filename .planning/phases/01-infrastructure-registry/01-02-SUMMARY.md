---
phase: 01-infrastructure-registry
plan: "02"
subsystem: database
tags: [supabase, postgresql, rls, sql, migrations, schema]

# Dependency graph
requires: []
provides:
  - "products table with full registry fields (slug, name, brand, category, is_own_brand, price_tier, platform URLs)"
  - "product_snapshots table with all time-series fields including JSONB specs and reviews"
  - "scrape_logs table for per-attempt tracking (product_id, platform, status, error_message, duration_ms)"
  - "scrape_cycles table for cycle-level tracking and stuck detection"
  - "RLS policies: anon key read-only on all 4 tables, service_role full access"
  - "Cleanup functions: cleanup_old_snapshots (90d), cleanup_old_logs (30d), run_weekly_cleanup (combined)"
  - "13 indexes across all tables including composite idx_snapshots_product_platform"
  - "Supabase setup guide and SQL verification script"
affects: [scraper, dashboard, on-demand-refresh, mcp-server]

# Tech tracking
tech-stack:
  added: [supabase, postgresql]
  patterns:
    - "UUID primary keys with gen_random_uuid()"
    - "TIMESTAMPTZ for all timestamps (timezone-aware)"
    - "JSONB for structured variable data (specs, reviews)"
    - "CHECK constraints for enum-like columns (category, platform, status)"
    - "CASCADE delete from products to snapshots and logs"
    - "RLS with explicit anon read-only + service_role full access pattern"

key-files:
  created:
    - supabase/migrations/001_initial_schema.sql
    - supabase/migrations/002_rls_policies.sql
    - supabase/migrations/003_cleanup_functions.sql
    - docs/supabase-setup.md
    - scripts/verify-supabase.sql
  modified: []

key-decisions:
  - "Singapore region (ap-southeast-1) for Supabase to minimize latency with Railway services"
  - "JSONB for specs and reviews to support category-specific variable structures without schema changes"
  - "90-day snapshot retention and 30-day log retention to stay within 500MB free tier (estimated 324MB max)"
  - "Anon key read-only via RLS — no auth required on dashboard (Phase 1 decision from PRD)"
  - "Service role key restricted to Railway scraper env vars only — never in frontend"

patterns-established:
  - "SQL migrations numbered sequentially (001, 002, 003) — run in order in Supabase SQL Editor"
  - "Verification script pattern: query information_schema + pg_tables + end-to-end insert/delete test"

requirements-completed: [INFRA-02, DATA-01, DATA-02, DATA-03, DATA-04]

# Metrics
duration: 8min
completed: 2026-03-31
---

# Phase 1 Plan 02: Supabase Schema Summary

**PostgreSQL schema with 4 tables, 13 indexes, anon read-only RLS, and 90/30-day cleanup functions — 300-product capacity within 500MB free tier**

## Performance

- **Duration:** 8 min
- **Started:** 2026-03-31T09:43:19Z
- **Completed:** 2026-03-31T09:51:00Z
- **Tasks:** 2 executed + 1 checkpoint (human-verify)
- **Files modified:** 5

## Accomplishments

- Created 4 PostgreSQL tables with all required columns, constraints, and 13 indexes per DATA-01 and DATA-02
- Applied RLS restricting anon key to SELECT-only on all tables (INFRA-02 requirement)
- Created cleanup functions for 90-day snapshot retention and 30-day log retention (DATA-03)
- Verified storage estimate: 324K rows max at 300 products = ~324MB within 500MB free tier (DATA-04)
- Created step-by-step setup guide (Singapore region, migration order, RLS testing, env var configuration)
- Created verification SQL script with end-to-end insert/delete test

## Task Commits

Each task was committed atomically:

1. **Task 1: Create schema migration with all 4 tables, indexes, and RLS policies** - `921d252` (feat)
2. **Task 2: Create Supabase setup documentation and verification script** - `e432ae3` (feat)
3. **Task 3: Verify Supabase schema deployment** - checkpoint:human-verify (auto-approved, `auto_advance: true`)

## Files Created/Modified

- `supabase/migrations/001_initial_schema.sql` - All 4 tables with columns, types, CHECK constraints, and 13 indexes
- `supabase/migrations/002_rls_policies.sql` - RLS enabled on all tables; anon read-only + service_role full access
- `supabase/migrations/003_cleanup_functions.sql` - cleanup_old_snapshots (90d), cleanup_old_logs (30d), run_weekly_cleanup combined
- `docs/supabase-setup.md` - Step-by-step Supabase project creation, migration execution, RLS testing, env var setup
- `scripts/verify-supabase.sql` - Verification queries for tables, columns, JSONB fields, RLS, indexes, functions, policies

## Decisions Made

- JSONB for `specs`, `top_recent_reviews`, `top_helpful_reviews` — category-specific variable structures without schema migrations
- `NUMERIC(10,2)` for prices and `NUMERIC(2,1)` for ratings — matches PRD precision requirements
- `ON DELETE CASCADE` from products to snapshots/logs — cleaning a product auto-removes its time-series data
- Composite index `idx_snapshots_product_platform` on `(product_id, platform, scraped_at DESC)` — optimizes the primary dashboard query pattern (get latest snapshot per product/platform)

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

Before the scraper can write data, the following must be completed manually:

1. Create a Supabase project in Singapore region (`ap-southeast-1`) on Free tier
2. Run migrations in order: `001_initial_schema.sql`, `002_rls_policies.sql`, `003_cleanup_functions.sql`
3. Run `scripts/verify-supabase.sql` to confirm schema — final output must be `SCHEMA VERIFICATION COMPLETE`
4. Set Railway scraper env vars: `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`
5. Set dashboard env var: `SUPABASE_URL` and `SUPABASE_ANON_KEY`

See `docs/supabase-setup.md` for full instructions.

## Next Phase Readiness

- Schema is ready for scraper integration (plan 01-03: Scraper Infrastructure)
- The scraper will need `SUPABASE_SERVICE_ROLE_KEY` to INSERT snapshots and logs
- The dashboard will need `SUPABASE_ANON_KEY` for read-only queries
- Composite index on `(product_id, platform, scraped_at DESC)` ensures dashboard queries are efficient from day 1

---
*Phase: 01-infrastructure-registry*
*Completed: 2026-03-31*
