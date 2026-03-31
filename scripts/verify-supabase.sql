-- =============================================================================
-- Supabase Schema Verification Script
-- Kreo Competitor Intelligence
-- =============================================================================
-- Run this in the Supabase SQL Editor after running all 3 migrations.
-- Expected final output: "SCHEMA VERIFICATION COMPLETE"
-- =============================================================================

-- 1. Verify all 4 tables exist
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public'
AND table_name IN ('products', 'product_snapshots', 'scrape_logs', 'scrape_cycles')
ORDER BY table_name;
-- Expected: 4 rows

-- 2. Verify products table columns
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'products' AND table_schema = 'public'
ORDER BY ordinal_position;

-- 3. Verify product_snapshots has JSONB columns
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'product_snapshots' AND table_schema = 'public'
AND data_type = 'jsonb';
-- Expected: specs, top_recent_reviews, top_helpful_reviews

-- 4. Verify RLS is enabled on all tables
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('products', 'product_snapshots', 'scrape_logs', 'scrape_cycles');
-- Expected: all 4 rows with rowsecurity = true

-- 5. Verify indexes exist
SELECT indexname FROM pg_indexes
WHERE schemaname = 'public'
AND indexname LIKE 'idx_%'
ORDER BY indexname;
-- Expected: idx_products_category, idx_products_brand, idx_products_is_own_brand, idx_products_active,
--           idx_snapshots_product_id, idx_snapshots_platform, idx_snapshots_scraped_at, idx_snapshots_product_platform,
--           idx_scrape_logs_product_id, idx_scrape_logs_scraped_at, idx_scrape_logs_status,
--           idx_scrape_cycles_status, idx_scrape_cycles_started_at

-- 6. Verify cleanup functions exist
SELECT routine_name FROM information_schema.routines
WHERE routine_schema = 'public'
AND routine_name IN ('cleanup_old_snapshots', 'cleanup_old_logs', 'run_weekly_cleanup');
-- Expected: 3 rows

-- 7. Verify RLS policies
SELECT policyname, tablename, cmd
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;
-- Expected: 8 policies (4 anon read + 4 service_role all)

-- 8. Test: insert a test product and snapshot, then clean up
INSERT INTO products (slug, name, brand, category, is_own_brand, price_tier, amazon_asin)
VALUES ('test-product', 'Test Product', 'TestBrand', 'mouse', false, 'mid', 'B0TEST123');

INSERT INTO product_snapshots (product_id, platform, title, price_inr, rating)
SELECT id, 'amazon', 'Test Product Title', 999.00, 4.2 FROM products WHERE slug = 'test-product';

-- Verify insert worked
SELECT p.slug, s.platform, s.price_inr FROM products p
JOIN product_snapshots s ON s.product_id = p.id
WHERE p.slug = 'test-product';
-- Expected: 1 row with slug='test-product', platform='amazon', price_inr=999.00

-- Clean up test data
DELETE FROM products WHERE slug = 'test-product';
-- Note: product_snapshots rows are CASCADE deleted when product is deleted

SELECT 'SCHEMA VERIFICATION COMPLETE' AS result;
