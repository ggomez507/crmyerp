# Supabase Setup Guide for Odoo 17.0

## 1. Create Supabase Project

1. Go to [supabase.com](https://supabase.com) and sign in
2. Click **"New Project"**
3. Fill in:
   - **Name**: `odoo-erp` (or your choice)
   - **Database Password**: Generate a strong password - **SAVE THIS!**
   - **Region**: Choose closest to your users
   - **Pricing Plan**: Free tier works for development

4. Click **"Create new project"** (takes ~2 minutes)

## 2. Get Connection Details

Once project is ready, go to **Settings → Database**:

```
Host: db.xxxxxxxxxxxxx.supabase.co
Port: 5432
Database: postgres
User: postgres
Password: [your database password]
```

Copy these to your `.env` file:
```env
SUPABASE_DB_HOST=db.xxxxxxxxxxxxx.supabase.co
SUPABASE_DB_PORT=5432
SUPABASE_DB_NAME=postgres
SUPABASE_DB_USER=postgres
SUPABASE_DB_PASSWORD=your-password-here
```

## 3. Run Required Migrations

Go to **SQL Editor** in Supabase Dashboard and run each migration:

### Migration 1: Extensions (Required)
```sql
-- Copy from supabase/migrations/001_init_extensions.sql
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS btree_gin;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
```

### Migration 2: Database Config (Optional)
```sql
-- Copy from supabase/migrations/002_create_odoo_database.sql
GRANT ALL PRIVILEGES ON DATABASE postgres TO postgres;
GRANT ALL ON SCHEMA public TO postgres;
ALTER DATABASE postgres SET default_transaction_isolation = 'read committed';
ALTER DATABASE postgres SET timezone = 'UTC';
```

## 4. Configure Connection Pooling (Recommended)

Go to **Settings → Database → Connection Pooling**:

- **Mode**: Transaction
- **Pool Size**: 20 (adjust based on Odoo workers)
- **Pool Name**: `odoo-pool`

This gives you a pooled connection string:
```
Host: aws-0-region.pooler.supabase.com
Port: 6543
```

Use pooled connection for better performance with multiple workers.

## 5. Enable Realtime (Optional)

For live updates (POS, chat, etc.):
1. Go to **Database → Replication**
2. Enable replication for tables you need realtime on
3. Or enable for all: `ALTER PUBLICATION supabase_realtime ADD TABLE *;`

## 6. Backup Configuration

1. Go to **Settings → Database → Backups**
2. Enable **Point-in-Time Recovery** (PITR)
3. Set retention: 7 days (free tier) or more on paid plans

## 7. Security Settings

### Database Roles
- `postgres` - Superuser (owner)
- `authenticator` - For Supabase Auth (don't modify)
- `anon` - Anonymous access (don't modify)
- `service_role` - Service role (full access, keep secret!)

### Network Restrictions
Go to **Settings → Database → Network Restrictions**:
- Add your Cloudflare IP ranges
- Or allow all (0.0.0.0/0) for development only

## 8. Get API Keys (for MCP)

Go to **Settings → API**:
- **Project URL**: `https://xxxxxxxxxxxxx.supabase.co`
- **Anon Key**: Public key (safe for client)
- **Service Role Key**: Secret key (full access, keep secure!)

Add to `.env`:
```env
SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

## 9. MCP Access Token (for Automated Deployment)

1. Go to **Account Settings → Access Tokens**
2. Create new token with **Database** permissions
3. Add to `.env`:
```env
SUPABASE_ACCESS_TOKEN=your-access-token
SUPABASE_PROJECT_REF=xxxxxxxxxxxxx  # From project URL
```

## 10. Test Connection

```bash
# From your machine
psql "postgresql://postgres:YOUR_PASSWORD@db.xxxxxxxxxxxxx.supabase.co:5432/postgres"

# Should connect and show: postgres=>
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Connection timeout | Check Network Restrictions, allow 0.0.0.0/0 temporarily |
| Extension not allowed | Some extensions require paid plan (pg_stat_statements) |
| Password auth failed | Reset database password in Settings → Database |
| Too many connections | Enable connection pooling, reduce Odoo workers |

## Free Tier Limits

- **Database**: 500 MB
- **Bandwidth**: 2 GB/month
- **Backups**: 7 days PITR
- **Connection pooling**: Included
- **Realtime**: 200 concurrent connections

For production, consider **Pro plan** ($25/month) for:
- 8 GB database
- 250 GB bandwidth
- 28 days PITR
- Priority support