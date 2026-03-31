#!/usr/bin/env bash
set -euo pipefail

echo "=== Railway Deployment Verification ==="
echo ""

# Check 1: railway CLI authenticated
echo "[1/5] Checking Railway CLI..."
if command -v railway &> /dev/null; then
  echo "  OK: Railway CLI found"
else
  echo "  FAIL: Railway CLI not installed. Install: npm i -g @railway/cli"
  exit 1
fi

# Check 2: Verify project exists
echo "[2/5] Checking Railway project..."
railway status 2>/dev/null && echo "  OK: Project connected" || echo "  WARN: Run 'railway login' and 'railway link' first"

# Check 3: Check env vars are set (scraper service)
echo "[3/5] Checking scraper env vars..."
REQUIRED_VARS="SUPABASE_URL SUPABASE_SERVICE_ROLE_KEY FIRECRAWL_URL WEBSHARE_PROXY_HOST WEBSHARE_PROXY_PORT WEBSHARE_PROXY_USERNAME WEBSHARE_PROXY_PASSWORD"
for var in $REQUIRED_VARS; do
  railway variables 2>/dev/null | grep -q "$var" && echo "  OK: $var is set" || echo "  MISSING: $var"
done

# Check 4: Verify scraper health endpoint
echo "[4/5] Checking scraper health..."
SCRAPER_URL="${SCRAPER_PUBLIC_URL:-http://localhost:3000}"
curl -sf "$SCRAPER_URL/health" && echo "  OK: Scraper healthy" || echo "  WARN: Scraper not reachable at $SCRAPER_URL"

# Check 5: Source code secret scan
echo "[5/5] Scanning source for hardcoded secrets..."
if grep -rn "eyJhbGci\|supabase_service_role\|webshare.*password" --include="*.js" --include="*.ts" --include="*.json" services/ 2>/dev/null | grep -v "node_modules" | grep -v ".env"; then
  echo "  FAIL: Possible hardcoded secrets found!"
  exit 1
else
  echo "  OK: No hardcoded secrets detected"
fi

echo ""
echo "=== Verification Complete ==="
