// Run: node scripts/validate-registry.js
// Validates config/products.json against the JSON schema and checks for data quality issues

import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '..');

const registry = JSON.parse(readFileSync(join(root, 'config/products.json'), 'utf8'));
const products = registry.products;

let errors = 0;

// Check 1: No duplicate slugs
const slugs = products.map(p => p.slug);
const dupes = slugs.filter((s, i) => slugs.indexOf(s) !== i);
if (dupes.length > 0) {
  console.error(`FAIL: Duplicate slugs: ${dupes.join(', ')}`);
  errors++;
} else {
  console.log(`PASS: ${products.length} products, all slugs unique`);
}

// Check 2: All 7 categories covered
const REQUIRED_CATEGORIES = ['mouse', 'keyboard', 'headset', 'mousepad', 'webcam', 'microphone', 'controller'];
const categories = new Set(products.map(p => p.category));
const missing = REQUIRED_CATEGORIES.filter(c => !categories.has(c));
if (missing.length > 0) {
  console.error(`FAIL: Missing categories: ${missing.join(', ')}`);
  errors++;
} else {
  console.log('PASS: All 7 categories covered');
}

// Check 3: At least one own-brand product
const ownBrand = products.filter(p => p.is_own_brand);
if (ownBrand.length === 0) {
  console.error('FAIL: No own-brand products found');
  errors++;
} else {
  console.log(`PASS: ${ownBrand.length} own-brand products`);
}

// Check 4: Every product has at least one platform URL
const noPlatform = products.filter(p => !p.amazon_asin && !p.flipkart_url && !p.d2c_url);
if (noPlatform.length > 0) {
  console.error(`FAIL: Products with no platform URL: ${noPlatform.map(p => p.slug).join(', ')}`);
  errors++;
} else {
  console.log('PASS: All products have at least one platform URL');
}

// Check 5: Valid price tiers
const invalidTiers = products.filter(p => !['budget', 'mid', 'premium'].includes(p.price_tier));
if (invalidTiers.length > 0) {
  console.error(`FAIL: Invalid price tiers: ${invalidTiers.map(p => `${p.slug}=${p.price_tier}`).join(', ')}`);
  errors++;
} else {
  console.log('PASS: All price tiers valid');
}

// Check 6: Slug format (lowercase kebab-case)
const badSlugs = products.filter(p => !/^[a-z0-9-]+$/.test(p.slug));
if (badSlugs.length > 0) {
  console.error(`FAIL: Invalid slug format: ${badSlugs.map(p => p.slug).join(', ')}`);
  errors++;
} else {
  console.log('PASS: All slugs in valid kebab-case format');
}

// Check 7: Valid categories
const invalidCategories = products.filter(p => !REQUIRED_CATEGORIES.includes(p.category));
if (invalidCategories.length > 0) {
  console.error(`FAIL: Invalid categories: ${invalidCategories.map(p => `${p.slug}=${p.category}`).join(', ')}`);
  errors++;
} else {
  console.log('PASS: All categories are valid enum values');
}

// Check 8: Required fields present
const missingFields = products.filter(p =>
  !p.slug || !p.name || !p.brand || !p.category || typeof p.is_own_brand !== 'boolean' || !p.price_tier
);
if (missingFields.length > 0) {
  console.error(`FAIL: Products missing required fields: ${missingFields.map(p => p.slug || 'unknown').join(', ')}`);
  errors++;
} else {
  console.log('PASS: All required fields present on every product');
}

// Summary by category
console.log('\n--- Category Summary ---');
for (const cat of REQUIRED_CATEGORIES) {
  const catProducts = products.filter(p => p.category === cat);
  const own = catProducts.filter(p => p.is_own_brand).length;
  const comp = catProducts.filter(p => !p.is_own_brand).length;
  console.log(`${cat}: ${catProducts.length} total (${own} own-brand, ${comp} competitor)`);
}

console.log(`\nTotal: ${products.length} products`);

if (errors > 0) {
  console.error(`\n${errors} error(s) found. Fix before seeding.`);
  process.exit(1);
} else {
  console.log('\nAll checks passed. Registry is valid.');
}
