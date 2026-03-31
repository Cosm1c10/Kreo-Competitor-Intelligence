-- =============================================================================
-- Migration 002: Row Level Security Policies
-- Kreo Competitor Intelligence — Supabase PostgreSQL
-- =============================================================================
-- Enables RLS on all 4 tables.
-- Anon key: read-only SELECT on all tables (safe for React dashboard frontend).
-- Service role key: full access INSERT/UPDATE/DELETE (Railway scraper only).
-- SECURITY: Service role key must NEVER be exposed in frontend code or env vars.
-- =============================================================================

-- Enable RLS on all tables
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_snapshots ENABLE ROW LEVEL SECURITY;
ALTER TABLE scrape_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE scrape_cycles ENABLE ROW LEVEL SECURITY;

-- Anon key: read-only on all tables
CREATE POLICY "anon_read_products" ON products FOR SELECT TO anon USING (true);
CREATE POLICY "anon_read_snapshots" ON product_snapshots FOR SELECT TO anon USING (true);
CREATE POLICY "anon_read_logs" ON scrape_logs FOR SELECT TO anon USING (true);
CREATE POLICY "anon_read_cycles" ON scrape_cycles FOR SELECT TO anon USING (true);

-- Service role: full access (service_role bypasses RLS by default, but explicit for clarity)
CREATE POLICY "service_all_products" ON products FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "service_all_snapshots" ON product_snapshots FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "service_all_logs" ON scrape_logs FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE POLICY "service_all_cycles" ON scrape_cycles FOR ALL TO service_role USING (true) WITH CHECK (true);
