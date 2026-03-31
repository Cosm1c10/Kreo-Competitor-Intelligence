-- =============================================================================
-- Migration 003: Cleanup Functions
-- Kreo Competitor Intelligence — Supabase PostgreSQL
-- =============================================================================
-- Cleanup functions for data retention policy:
--   - product_snapshots: retain 90 days (per DATA-03)
--   - scrape_logs: retain 30 days (per DATA-03)
-- Storage estimate: 300 products * 3 platforms * 4 scrapes/day * 90 days = 324,000 snapshot rows
-- At ~1KB per row: ~324MB — within 500MB Supabase free tier (per DATA-04)
-- Run weekly via pg_cron or Railway scheduled job calling run_weekly_cleanup()
-- =============================================================================

-- Cleanup function: delete snapshots older than 90 days
CREATE OR REPLACE FUNCTION cleanup_old_snapshots()
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM product_snapshots
  WHERE scraped_at < now() - INTERVAL '90 days';
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$;

-- Cleanup function: delete logs older than 30 days
CREATE OR REPLACE FUNCTION cleanup_old_logs()
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM scrape_logs
  WHERE scraped_at < now() - INTERVAL '30 days';
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$;

-- Combined cleanup (call this from a weekly cron/pg_cron)
CREATE OR REPLACE FUNCTION run_weekly_cleanup()
RETURNS TABLE(snapshots_deleted INTEGER, logs_deleted INTEGER)
LANGUAGE plpgsql
AS $$
BEGIN
  snapshots_deleted := cleanup_old_snapshots();
  logs_deleted := cleanup_old_logs();
  RETURN NEXT;
END;
$$;

-- Storage estimation helper
-- 300 products * 3 platforms * 4 scrapes/day * 90 days = 324,000 snapshot rows
-- Estimated ~1KB per snapshot row = ~324MB (within 500MB free tier)
COMMENT ON TABLE product_snapshots IS 'Estimated max: 324K rows at 300 products, 90-day retention. ~324MB within 500MB free tier.';
