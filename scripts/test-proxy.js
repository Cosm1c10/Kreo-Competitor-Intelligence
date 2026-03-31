// Run: node scripts/test-proxy.js [FIRECRAWL_URL]
// Requires: FIRECRAWL_URL env var (or pass as CLI arg)
// Tests: Makes 3 requests to httpbin.org/ip via Firecrawl to verify different proxy IPs

const FIRECRAWL_URL = process.argv[2] || process.env.FIRECRAWL_URL || 'http://localhost:3002';

async function checkProxyIP(requestNum) {
  const response = await fetch(`${FIRECRAWL_URL}/v1/scrape`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      url: 'https://httpbin.org/ip',
      formats: ['rawHtml']
    })
  });

  if (!response.ok) {
    throw new Error(`Request ${requestNum} failed: ${response.status} ${response.statusText}`);
  }

  const data = await response.json();
  // httpbin.org/ip returns JSON with "origin" field containing the IP
  const html = data.data?.rawHtml || data.data?.html || '';
  const ipMatch = html.match(/"origin"\s*:\s*"([^"]+)"/);
  const ip = ipMatch ? ipMatch[1] : 'UNKNOWN';
  console.log(`Request ${requestNum}: IP = ${ip}`);
  return ip;
}

async function main() {
  console.log(`Testing proxy rotation via Firecrawl at ${FIRECRAWL_URL}`);
  console.log('Making 3 requests to httpbin.org/ip...\n');

  const ips = [];
  for (let i = 1; i <= 3; i++) {
    try {
      const ip = await checkProxyIP(i);
      ips.push(ip);
      // Small delay between requests
      if (i < 3) await new Promise(r => setTimeout(r, 2000));
    } catch (err) {
      console.error(`Request ${i} ERROR: ${err.message}`);
      ips.push('ERROR');
    }
  }

  console.log('\n--- Results ---');
  const uniqueIPs = new Set(ips.filter(ip => ip !== 'ERROR' && ip !== 'UNKNOWN'));
  console.log(`Total IPs seen: ${uniqueIPs.size}`);
  console.log(`IPs: ${[...uniqueIPs].join(', ')}`);

  if (uniqueIPs.size === 0) {
    console.log('FAIL: No valid IPs returned. Check Firecrawl and proxy config.');
    process.exit(1);
  } else if (uniqueIPs.size === 1) {
    console.log('WARN: Only 1 unique IP seen. Proxy rotation may not be working (or 3 requests is too few to guarantee rotation).');
  } else {
    console.log('PASS: Multiple IPs seen — proxy rotation is working.');
  }
}

main().catch(err => { console.error(err); process.exit(1); });
