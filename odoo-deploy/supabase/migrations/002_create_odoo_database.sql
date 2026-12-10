-- ============================================
-- Supabase Migration: Create Odoo Database and User
-- ============================================
-- Run this in Supabase SQL Editor (connect to 'postgres' database)
-- Note: Supabase uses 'postgres' as default database, you may need to create a new database

-- Option 1: Use existing 'postgres' database (simpler, no CREATE DATABASE needed)
-- Just ensure the extensions are installed (see 001_init_extensions.sql)

-- Option 2: Create dedicated database (requires superuser, may not work on Supabase)
-- CREATE DATABASE odoo
--     WITH
--     OWNER = postgres
--     ENCODING = 'UTF8'
--     LC_COLLATE = 'en_US.UTF-8'
--     LC_CTYPE = 'en_US.UTF-8'
--     TEMPLATE = template0
--     CONNECTION LIMIT = -1;

-- Grant permissions to postgres user (default Supabase user)
GRANT ALL PRIVILEGES ON DATABASE postgres TO postgres;
GRANT ALL ON SCHEMA public TO postgres;

-- Configure database for Odoo performance
ALTER DATABASE postgres SET default_transaction_isolation = 'read committed';
ALTER DATABASE postgres SET timezone = 'UTC';

-- Verify
SELECT datname, datcollate, datctype FROM pg_database WHERE datname = 'postgres';