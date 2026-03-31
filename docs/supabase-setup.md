# Supabase Setup Guide

## Overview

This guide walks through creating and configuring the Supabase PostgreSQL database for Kreo Competitor Intelligence. The database stores product registry data, time-series price/rating snapshots, scrape logs, and scrape cycle tracking.

## 1. Create Supabase Project

1. Go to [https://supabase.com](https://supabase.com) and sign in
2. Click **New Project**
3. Set the project name: `kreo-competitor-intelligence`
4. Set a strong database password (save this — it cannot be recovered)
5. Select region: **Southeast Asia (Singapore)** — `ap-southeast-1`
   - Important: Singapore minimizes latency for Railway services (also recommended in Singapore region)
6. Select plan: **Free**
7. Click **Create new project** and wait ~2 minutes for provisioning

## 2. Retrieve API Keys

Navigate to **Settings > API** in your Supabase project dashboard.

You will need two keys:

| Key | Location | Use | Security |
|-----|----------|-----|----------|
| `SUPABASE_URL` | Project URL field | All clients | Safe to expose |
| `SUPABASE_ANON_KEY` | `anon` `public` row | React dashboard (read-only) | Safe for frontend |
| `SUPABASE_SERVICE_ROLE_KEY` | `service_role` row | Railway scraper only | **NEVER in frontend** |

> **SECURITY WARNING:** The `SUPABASE_SERVICE_ROLE_KEY` bypasses Row Level Security and has full database access. It must NEVER be included in frontend code, browser-accessible files, or any public repository. Set it ONLY in Railway environment variables for the scraper service.

## 3. Run Migrations

Open the **SQL Editor** in your Supabase dashboard (left sidebar).

Run the migration files in this exact order:

### Step 1: Initial Schema

Copy the full contents of `supabase/migrations/001_initial_schema.sql` and paste into the SQL Editor. Click **Run**.

Expected: Creates 4 tables (`products`, `product_snapshots`, `scrape_logs`, `scrape_cycles`) with all columns, constraints, and 13 indexes. No error output.

### Step 2: RLS Policies

Copy the full contents of `supabase/migrations/002_rls_policies.sql` and paste into the SQL Editor. Click **Run**.

Expected: Enables Row Level Security on all 4 tables and creates 8 policies (4 anon read-only + 4 service_role full access). No error output.

### Step 3: Cleanup Functions

Copy the full contents of `supabase/migrations/003_cleanup_functions.sql` and paste into the SQL Editor. Click **Run**.

Expected: Creates 3 PostgreSQL functions (`cleanup_old_snapshots`, `cleanup_old_logs`, `run_weekly_cleanup`). No error output.

## 4. Verify Schema

Run `scripts/verify-supabase.sql` in the SQL Editor to confirm everything was created correctly.

Expected final output: `SCHEMA VERIFICATION COMPLETE`

You can also visually verify in **Table Editor** — confirm 4 tables are visible:
- `products`
- `product_snapshots`
- `scrape_logs`
- `scrape_cycles`

## 5. Test RLS Access

To confirm RLS is working correctly, test with the anon key:

```javascript
// Using the anon key — should succeed
const { data } = await supabase.from('products').select('*')

// Using the anon key — should fail with RLS error
const { error } = await supabase.from('products').insert({ slug: 'test', ... })
// Expected: "new row violates row-level security policy"
```

## 6. Set Environment Variables in Railway

After verifying the schema, add these environment variables to the Railway scraper service:

| Variable | Value | Notes |
|----------|-------|-------|
| `SUPABASE_URL` | `https://xxxx.supabase.co` | From Settings > API |
| `SUPABASE_SERVICE_ROLE_KEY` | `eyJ...` | From Settings > API — scraper only |

The React dashboard frontend uses `SUPABASE_ANON_KEY` (set in Vercel/Railway frontend env).

## 7. Storage Monitoring

Monitor database size at **Database > Database Size** in your Supabase dashboard.

**Capacity estimate:**
- 300 products × 3 platforms × 4 scrapes/day × 90 days = 324,000 snapshot rows
- ~1KB per row = ~324MB storage used
- Free tier limit: 500MB
- Safety margin: ~176MB (~35% headroom)

If approaching the 500MB limit, run `SELECT run_weekly_cleanup()` in the SQL Editor to immediately purge old data, or reduce the tracked product count.

## 8. Scheduling the Weekly Cleanup

The cleanup functions remove snapshots older than 90 days and logs older than 30 days. Schedule the combined cleanup weekly via either:

**Option A — pg_cron (Supabase built-in, recommended):**
```sql
-- Run cleanup every Sunday at 2:00 AM UTC
SELECT cron.schedule('weekly-cleanup', '0 2 * * 0', $$SELECT run_weekly_cleanup()$$);
```

**Option B — Railway scheduled job:** Set a weekly Railway service job that calls a cleanup endpoint on the scraper (see scraper documentation for the `/cleanup` endpoint).

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `relation "products" already exists` | Migration already ran | Skip or reset schema |
| `permission denied for table products` | Using wrong key | Use service_role key for writes |
| `new row violates row-level security policy` | Anon key trying to write | Expected behavior — use service_role key |
| `function cleanup_old_snapshots() does not exist` | Migration 003 not run yet | Run 003_cleanup_functions.sql first |
