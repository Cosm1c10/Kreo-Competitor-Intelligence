// Run: node scripts/test-firecrawl.js [FIRECRAWL_URL]
// Tests: Scrapes a real Amazon India product page via Firecrawl with JSON schema extraction

const FIRECRAWL_URL = process.argv[2] || process.env.FIRECRAWL_URL || 'http://localhost:3002';

// Test ASIN: a popular, stable Amazon India product (Logitech G102 mouse)
const TEST_URL = 'https://www.amazon.in/dp/B08LT9BMPP';

const EXTRACTION_SCHEMA = {
  type: 'object',
  properties: {
    title: { type: 'string', description: 'Product title' },
    price: { type: 'string', description: 'Current selling price' },
    mrp: { type: 'string', description: 'Original/MRP price' },
    rating: { type: 'string', description: 'Star rating e.g. 4.2 out of 5' },
    review_count: { type: 'string', description: 'Number of reviews' },
    availability: { type: 'string', description: 'In stock or out of stock' }
  },
  required: ['title']
};

async function main() {
  console.log(`Testing Firecrawl scrape at ${FIRECRAWL_URL}`);
  console.log(`Target: ${TEST_URL}\n`);

  const startTime = Date.now();

  const response = await fetch(`${FIRECRAWL_URL}/v1/scrape`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      url: TEST_URL,
      formats: ['extract'],
      extract: {
        schema: EXTRACTION_SCHEMA
      }
    })
  });

  const durationMs = Date.now() - startTime;

  if (!response.ok) {
    const errorText = await response.text();
    console.error(`FAIL: HTTP ${response.status} — ${errorText}`);
    process.exit(1);
  }

  const data = await response.json();
  console.log(`Response received in ${durationMs}ms`);
  console.log('\n--- Extracted Data ---');
  console.log(JSON.stringify(data.data?.extract || data.data, null, 2));

  // Validate we got something useful
  const extract = data.data?.extract || {};
  const checks = {
    'Has title': !!extract.title,
    'Has price': !!extract.price,
    'Has rating': !!extract.rating,
    'Response under 30s': durationMs < 30000
  };

  console.log('\n--- Checks ---');
  let allPassed = true;
  for (const [check, passed] of Object.entries(checks)) {
    console.log(`${passed ? 'PASS' : 'FAIL'}: ${check}`);
    if (!passed) allPassed = false;
  }

  if (allPassed) {
    console.log('\nSUCCESS: Firecrawl scrape working end-to-end.');
  } else {
    console.log('\nWARNING: Some checks failed. Review output above.');
    process.exit(1);
  }
}

main().catch(err => { console.error(err); process.exit(1); });
