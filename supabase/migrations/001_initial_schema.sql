-- =============================================================================
-- Migration 001: Initial Schema
-- Kreo Competitor Intelligence — Supabase PostgreSQL
-- =============================================================================
-- Creates 4 tables: products, product_snapshots, scrape_logs, scrape_cycles
-- products rows are permanent (never auto-deleted)
-- product_snapshots rows are cleaned up after 90 days (see 003_cleanup_functions.sql)
-- scrape_logs rows are cleaned up after 30 days (see 003_cleanup_functions.sql)
-- =============================================================================

-- Products table (registry — rows are permanent, never auto-deleted)
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,              -- unique internal ID e.g. "kreo-owl-mouse"
  name TEXT NOT NULL,                      -- human-readable name
  brand TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('mouse', 'keyboard', 'headset', 'mousepad', 'webcam', 'microphone', 'controller')),
  is_own_brand BOOLEAN NOT NULL DEFAULT false,
  price_tier TEXT NOT NULL CHECK (price_tier IN ('budget', 'mid', 'premium')),
  amazon_asin TEXT,                        -- Amazon India ASIN
  flipkart_url TEXT,                       -- Flipkart product URL (cleaned, no query params)
  d2c_url TEXT,                            -- Brand D2C website URL
  active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_products_category ON products (category);
CREATE INDEX idx_products_brand ON products (brand);
CREATE INDEX idx_products_is_own_brand ON products (is_own_brand);
CREATE INDEX idx_products_active ON products (active);

-- Product snapshots table (time-series — cleaned up after 90 days)
CREATE TABLE product_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  platform TEXT NOT NULL CHECK (platform IN ('amazon', 'flipkart', 'd2c')),
  scraped_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  title TEXT,
  price_inr NUMERIC(10,2),                -- current selling price in INR
  mrp_inr NUMERIC(10,2),                  -- original/MRP price
  discount_pct NUMERIC(5,2),              -- discount percentage
  rating NUMERIC(2,1),                     -- star rating e.g. 4.2
  review_count INTEGER,
  availability TEXT CHECK (availability IN ('in_stock', 'out_of_stock', 'unknown')),
  bestseller_rank INTEGER,
  specs JSONB DEFAULT '{}'::jsonb,         -- category-specific technical specs
  top_recent_reviews JSONB DEFAULT '[]'::jsonb,  -- top 10 most recent reviews
  top_helpful_reviews JSONB DEFAULT '[]'::jsonb, -- top 10 most helpful reviews
  full_url TEXT,
  seller TEXT,
  promo_badge TEXT,                        -- promotional badge text if any
  low_confidence BOOLEAN NOT NULL DEFAULT false,  -- flagged for anomalous data
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_snapshots_product_id ON product_snapshots (product_id);
CREATE INDEX idx_snapshots_platform ON product_snapshots (platform);
CREATE INDEX idx_snapshots_scraped_at ON product_snapshots (scraped_at DESC);
CREATE INDEX idx_snapshots_product_platform ON product_snapshots (product_id, platform, scraped_at DESC);

-- Scrape logs table (per-attempt log — cleaned up after 30 days)
CREATE TABLE scrape_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  platform TEXT NOT NULL CHECK (platform IN ('amazon', 'flipkart', 'd2c')),
  scraped_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  status TEXT NOT NULL CHECK (status IN ('success', 'failed')),
  error_message TEXT,
  duration_ms INTEGER,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_scrape_logs_product_id ON scrape_logs (product_id);
CREATE INDEX idx_scrape_logs_scraped_at ON scrape_logs (scraped_at DESC);
CREATE INDEX idx_scrape_logs_status ON scrape_logs (status);

-- Scrape cycles table (cycle-level tracking for stuck detection)
CREATE TABLE scrape_cycles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'running' CHECK (status IN ('running', 'completed', 'failed')),
  total_products INTEGER,
  success_count INTEGER DEFAULT 0,
  failure_count INTEGER DEFAULT 0,
  duration_ms INTEGER,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_scrape_cycles_status ON scrape_cycles (status);
CREATE INDEX idx_scrape_cycles_started_at ON scrape_cycles (started_at DESC);
