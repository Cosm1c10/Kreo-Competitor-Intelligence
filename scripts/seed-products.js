// Run: SUPABASE_URL=xxx SUPABASE_SERVICE_ROLE_KEY=xxx node scripts/seed-products.js
// Seeds the Supabase products table from config/products.json
// Idempotent: uses UPSERT on slug, safe to run multiple times
//
// Note: Requires @supabase/supabase-js — available in services/scraper/node_modules
// To run from repo root: cd services/scraper && npm install && cd ../..
// Or install globally: npm install -g @supabase/supabase-js

import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { createClient } from '@supabase/supabase-js';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '..');

const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.error('ERROR: Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY environment variables');
  console.error('Usage: SUPABASE_URL=https://xxx.supabase.co SUPABASE_SERVICE_ROLE_KEY=xxx node scripts/seed-products.js');
  process.exit(1);
}

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);

const registry = JSON.parse(readFileSync(join(root, 'config/products.json'), 'utf8'));
const products = registry.products;

async function seed() {
  console.log(`Seeding ${products.length} products into Supabase...`);

  const rows = products.map(p => ({
    slug: p.slug,
    name: p.name,
    brand: p.brand,
    category: p.category,
    is_own_brand: p.is_own_brand,
    price_tier: p.price_tier,
    amazon_asin: p.amazon_asin || null,
    flipkart_url: p.flipkart_url || null,
    d2c_url: p.d2c_url || null,
    active: true
  }));

  const { data, error } = await supabase
    .from('products')
    .upsert(rows, { onConflict: 'slug' })
    .select('slug');

  if (error) {
    console.error('Supabase error:', error.message);
    process.exit(1);
  }

  console.log(`Successfully upserted ${data.length} products.`);

  // Log by category
  const byCategory = {};
  for (const row of rows) {
    byCategory[row.category] = (byCategory[row.category] || 0) + 1;
  }
  console.log('\n--- Seeded by category ---');
  for (const [cat, count] of Object.entries(byCategory)) {
    console.log(`  ${cat}: ${count}`);
  }

  // Verify count
  const { count, error: countError } = await supabase
    .from('products')
    .select('*', { count: 'exact', head: true });

  if (countError) {
    console.error('Count error:', countError.message);
  } else {
    console.log(`\nTotal products in Supabase: ${count}`);
  }
}

seed().catch(err => { console.error(err); process.exit(1); });
