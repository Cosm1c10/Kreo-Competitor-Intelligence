# Railway Project Setup Guide

Step-by-step instructions to provision all 4 Phase 1 services on Railway.

All services must live in the same Railway project to use `.railway.internal` private networking. Never enable public URLs for Firecrawl, Playwright, or Redis.

---

## Prerequisites

- Railway account (Hobby plan, $5/month minimum)
- Railway CLI installed: `npm i -g @railway/cli`
- GitHub account with this repository forked/cloned as a private repo
- Webshare proxy credentials (host, port, username, password)
- Supabase project URL and service role key

---

## Step 1: Create the Railway Project

1. Go to [railway.app](https://railway.app) and sign in
2. Click **New Project**
3. Select **Empty Project**
4. Name the project: `kreo-competitor-intelligence`
5. Click **Create**

---

## Step 2: Add the Scraper Service

1. Inside the project, click **New** > **GitHub Repo**
2. Connect your GitHub account if not already connected
3. Select the `Kreo-Competitor-Intelligence` repository
4. Railway auto-detects `railway.toml` at the repo root — confirm it uses `services/scraper/Dockerfile`
5. Name this service: `scraper`
6. Click **Deploy**
7. Under **Settings > Networking**, enable a public URL for the scraper (needed for health check monitoring)
8. Set environment variables per the [Scraper Service section of docs/env-vars.md](./env-vars.md#scraper-service-kreo-scraper)

---

## Step 3: Add the Firecrawl Service

Firecrawl is deployed from the official open-source repository: `mendableai/firecrawl`

1. Click **New** > **GitHub Repo**
2. Search for or paste: `https://github.com/mendableai/firecrawl`
3. Set the **Root Directory** to `apps/api`
4. Name this service: `firecrawl`
5. Click **Deploy**
6. Under **Settings > Networking**, **do NOT enable a public URL** — Firecrawl communicates only via `.railway.internal`
7. Set environment variables per the [Firecrawl Service section of docs/env-vars.md](./env-vars.md#firecrawl-service):
   - `PORT` = `3002`
   - `REDIS_URL` = `redis://redis.railway.internal:6379`
   - `PLAYWRIGHT_MICROSERVICE_URL` = `http://playwright.railway.internal:3001`
   - `PROXY_SERVER` = `http://USERNAME:PASSWORD@p.webshare.io:80`
   - `PROXY_USERNAME` = your Webshare username
   - `PROXY_PASSWORD` = your Webshare password

---

## Step 4: Add the Playwright Service

Playwright is also deployed from `mendableai/firecrawl`, using a different subdirectory.

1. Click **New** > **GitHub Repo**
2. Select `mendableai/firecrawl` again
3. Set the **Root Directory** to `apps/playwright-service`
4. Name this service: `playwright`
5. Click **Deploy**
6. Under **Settings > Networking**, **do NOT enable a public URL** — Playwright communicates only via `.railway.internal`
7. Set environment variables:
   - `PORT` = `3001`

---

## Step 5: Add the Redis Plugin

1. Click **New** > **Database** > **Add Redis**
2. Railway provisions a managed Redis instance automatically
3. Name it: `redis`
4. **Do NOT enable a public URL** for Redis
5. Railway generates the `REDIS_URL` environment variable automatically
   - The internal hostname will be `redis.railway.internal:6379`
   - Share this variable with the Firecrawl service by referencing it in Firecrawl's env vars

---

## Step 6: Configure Internal Networking

All 4 services (scraper, firecrawl, playwright, redis) must be in the same Railway project. Verify this by:

1. Go to your project overview — all 4 services appear on the same canvas
2. Internal DNS resolves automatically via `.railway.internal` hostnames:
   - Scraper reaches Firecrawl at: `http://firecrawl.railway.internal:3002`
   - Firecrawl reaches Playwright at: `http://playwright.railway.internal:3001`
   - Firecrawl reaches Redis at: `redis://redis.railway.internal:6379`

No additional networking configuration is needed. Railway handles private networking within a project automatically.

---

## Step 7: Security Verification

Before going live, verify the following security requirements from PRD Section 23:

- [ ] Firecrawl has **no public URL** (Settings > Networking > Public Networking = disabled)
- [ ] Playwright has **no public URL**
- [ ] Redis has **no public URL**
- [ ] Scraper has a public URL (required for health check monitoring)
- [ ] `SUPABASE_SERVICE_ROLE_KEY` is set only on the scraper service — never on any frontend service
- [ ] No credentials appear in any source file (run `bash scripts/verify-railway.sh` to confirm)

---

## Step 8: Deploy and Verify

1. Trigger a manual deploy for all 4 services if not already auto-deployed
2. Check the **Deployments** tab for each service — status should be **Active**
3. Verify scraper health endpoint:
   ```bash
   curl https://YOUR-SCRAPER-URL.railway.app/health
   ```
   Expected response:
   ```json
   {"status":"ok","service":"kreo-scraper","timestamp":"2026-..."}
   ```
4. Run the full verification script:
   ```bash
   bash scripts/verify-railway.sh
   ```

---

## Troubleshooting

**Firecrawl cannot reach Redis:**
- Confirm both services are in the same Railway project
- Confirm `REDIS_URL` in Firecrawl is set to `redis://redis.railway.internal:6379`

**Firecrawl cannot reach Playwright:**
- Confirm `PLAYWRIGHT_MICROSERVICE_URL` is `http://playwright.railway.internal:3001`
- Confirm Playwright service is deployed and healthy (check Deployments tab)

**Scraper /health returns 404:**
- Confirm `railway.toml` `healthcheckPath` is `/health`
- Confirm the scraper deployed from the correct Dockerfile
- Check Railway deployment logs for startup errors

**Build fails for scraper:**
- Confirm `railway.toml` is at the repository root
- Confirm `dockerfilePath` points to `services/scraper/Dockerfile`
- Check that `services/scraper/src/index.js` exists in the repo

---

## Internal Hostname Reference

| Service | Internal Hostname | Port |
|---------|------------------|------|
| Firecrawl | `firecrawl.railway.internal` | `3002` |
| Playwright | `playwright.railway.internal` | `3001` |
| Redis | `redis.railway.internal` | `6379` |
| Scraper | `scraper.railway.internal` | `3000` |

The scraper service name in Railway must match exactly for `.railway.internal` DNS to resolve. Railway derives the hostname from the service name you set.
