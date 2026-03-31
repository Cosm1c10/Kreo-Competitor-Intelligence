# Environment Variables Reference

All secrets MUST be set as Railway environment variables. NEVER hardcode in source.

## Scraper Service (kreo-scraper)

| Variable | Description | Example | Source |
|----------|-------------|---------|--------|
| `SUPABASE_URL` | Supabase project URL | `https://xxxxx.supabase.co` | Supabase Dashboard > Settings > API |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase service role key (NEVER in frontend) | `eyJhbGci...` | Supabase Dashboard > Settings > API |
| `FIRECRAWL_URL` | Firecrawl internal URL | `http://firecrawl.railway.internal:3002` | Railway internal networking |
| `REDIS_URL` | Redis internal URL (used by Firecrawl, not scraper directly) | `redis://redis.railway.internal:6379` | Railway internal networking |
| `WEBSHARE_PROXY_HOST` | Webshare proxy hostname | `p.webshare.io` | Webshare Dashboard > Proxy > List |
| `WEBSHARE_PROXY_PORT` | Webshare proxy port | `80` | Webshare Dashboard > Proxy > List |
| `WEBSHARE_PROXY_USERNAME` | Webshare proxy username | `xxxxxxxx` | Webshare Dashboard > Proxy > List |
| `WEBSHARE_PROXY_PASSWORD` | Webshare proxy password | `xxxxxxxx` | Webshare Dashboard > Proxy > List |
| `PORT` | Server port (Railway sets automatically) | `3000` | Railway (auto-assigned) |
| `NODE_ENV` | Node environment | `production` | Set manually |

## Firecrawl Service

| Variable | Description | Example |
|----------|-------------|---------|
| `PORT` | Firecrawl API port | `3002` |
| `REDIS_URL` | Redis connection for job queue | `redis://redis.railway.internal:6379` |
| `PLAYWRIGHT_MICROSERVICE_URL` | Playwright internal URL | `http://playwright.railway.internal:3001` |
| `PROXY_SERVER` | Webshare proxy for all requests | `http://USERNAME:PASSWORD@p.webshare.io:80` |
| `PROXY_USERNAME` | Webshare username | `xxxxxxxx` |
| `PROXY_PASSWORD` | Webshare password | `xxxxxxxx` |

## Playwright Service

| Variable | Description | Example |
|----------|-------------|---------|
| `PORT` | Playwright service port | `3001` |

## Redis Service

Railway Redis plugin — no manual env vars needed. Redis URL auto-generated as `redis://redis.railway.internal:6379` and shared with other services via Railway's internal networking.
