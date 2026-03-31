# Firecrawl Configuration Reference

## Deployment

Firecrawl is self-hosted on Railway, deployed from the `mendableai/firecrawl` repository (`apps/api` directory). It is accessible to other Railway services only via the internal network — no public URL is required for production use.

**Internal URL:** `http://firecrawl.railway.internal:3002`

---

## Required Environment Variables (Firecrawl service on Railway)

Set these in the Railway dashboard under the Firecrawl service's environment variables.

| Variable | Value | Description |
|----------|-------|-------------|
| `PORT` | `3002` | Firecrawl API port |
| `REDIS_URL` | `redis://redis.railway.internal:6379` | Redis job queue (internal networking) |
| `PLAYWRIGHT_MICROSERVICE_URL` | `http://playwright.railway.internal:3001` | Playwright headless browser fallback |
| `PROXY_SERVER` | `http://USERNAME:PASSWORD@p.webshare.io:80` | Webshare residential proxy — replace with actual credentials |
| `PROXY_USERNAME` | `your-webshare-username` | Webshare proxy username |
| `PROXY_PASSWORD` | `your-webshare-password` | Webshare proxy password |

> **Security:** Never hardcode credentials in source. Always set via Railway env vars. The `PROXY_SERVER` value must include your Webshare username and password in the URL format shown above.

---

## How Proxy Routing Works

Firecrawl automatically injects the `PROXY_SERVER` for all outbound HTTP requests. When `PROXY_SERVER` is set:

1. All HTTP/HTTPS requests Firecrawl makes are routed through the Webshare residential proxy pool.
2. Webshare rotates the egress IP on each connection by default — consecutive requests typically use different residential IPs.
3. No code changes are required in the scraper — proxy injection is handled entirely within Firecrawl's configuration.

---

## Playwright Fallback

Firecrawl falls back to Playwright when a basic HTTP fetch fails (e.g., JavaScript-rendered pages, anti-bot challenges). The `PLAYWRIGHT_MICROSERVICE_URL` must point to the Railway-internal Playwright service. The Playwright service also routes through the proxy when Firecrawl passes the proxy configuration.

---

## Request Format

All scrape requests use HTTP POST to `/v1/scrape`:

```bash
POST http://firecrawl.railway.internal:3002/v1/scrape
Content-Type: application/json

{
  "url": "https://www.amazon.in/dp/ASIN",
  "formats": ["extract"],
  "extract": {
    "schema": { ... }
  }
}
```

For raw HTML responses, use `"formats": ["rawHtml"]`.

---

## Testing

Use the scripts in `scripts/` to verify the configuration:

- `scripts/test-proxy.js` — verifies Webshare proxy IP rotation via httpbin.org/ip
- `scripts/test-firecrawl.js` — verifies end-to-end Amazon India scrape with structured extraction

Run with the public Firecrawl URL (temporarily enable if testing from outside Railway):

```bash
node scripts/test-proxy.js https://YOUR-FIRECRAWL-PUBLIC-URL
node scripts/test-firecrawl.js https://YOUR-FIRECRAWL-PUBLIC-URL
```

Or use `railway run` to execute within the Railway internal network using the internal URL.

---

## Webshare Proxy Details

- **Host:** `p.webshare.io`
- **Port:** `80`
- **Credentials:** Obtain from [Webshare Dashboard](https://proxy.webshare.io/) > Proxy > List
- **Plan:** Residential rotating proxies required (not datacenter)
- **Expected rotation:** Each new connection uses a different residential IP; confirmed via httpbin.org/ip test
