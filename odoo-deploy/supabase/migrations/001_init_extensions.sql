-- ============================================
-- Supabase Migration: Initialize PostgreSQL Extensions for Odoo
-- ============================================
-- Run this migration first in Supabase SQL Editor or via MCP

-- Required extensions for Odoo
CREATE EXTENSION IF NOT EXISTS pg_trgm;        -- Trigram matching for search
CREATE EXTENSION IF NOT EXISTS unaccent;       -- Remove accents for search
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";    -- UUID generation
CREATE EXTENSION IF NOT EXISTS btree_gin;      -- GIN index on btree types
CREATE EXTENSION IF NOT EXISTS btree_gist;     -- GiST index on btree types

-- Optional but recommended
CREATE EXTENSION IF NOT EXISTS pgcrypto;       -- Cryptographic functions
CREATE EXTENSION IF NOT EXISTS pg_stat_statements; -- Query statistics

-- Verify extensions
SELECT extname, extversion FROM pg_extension WHERE extname IN (
    'pg_trgm', 'unaccent', 'uuid-ossp', 'btree_gin', 'btree_gist', 'pgcrypto', 'pg_stat_statements'
);