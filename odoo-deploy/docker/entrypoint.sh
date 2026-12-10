#!/bin/bash
# ============================================
# Odoo 17.0 Entrypoint Script
# Handles: env substitution, DB init, migrations
# ============================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# --------------------------------------------
# Configuration
# --------------------------------------------
CONFIG_TEMPLATE="/etc/odoo/odoo.conf.template"
CONFIG_FILE="/etc/odoo/odoo.conf"
ODOO_BIN="/usr/local/bin/odoo"

# --------------------------------------------
# Substitute environment variables in config
# --------------------------------------------
log_info "Generating Odoo configuration from template..."

if [ ! -f "$CONFIG_TEMPLATE" ]; then
    log_error "Config template not found at $CONFIG_TEMPLATE"
    exit 1
fi

# Use envsubst to replace ${VAR} patterns
if command -v envsubst &> /dev/null; then
    envsubst < "$CONFIG_TEMPLATE" > "$CONFIG_FILE"
else
    # Fallback: manual substitution for critical vars
    log_warn "envsubst not found, using sed fallback"
    cp "$CONFIG_TEMPLATE" "$CONFIG_FILE"
    sed -i "s|\${DB_HOST}|${DB_HOST:-localhost}|g" "$CONFIG_FILE"
    sed -i "s|\${DB_PORT}|${DB_PORT:-5432}|g" "$CONFIG_FILE"
    sed -i "s|\${DB_USER}|${DB_USER:-odoo}|g" "$CONFIG_FILE"
    sed -i "s|\${DB_PASSWORD}|${DB_PASSWORD:-}|g" "$CONFIG_FILE"
    sed -i "s|\${DB_NAME}|${DB_NAME:-postgres}|g" "$CONFIG_FILE"
    sed -i "s|\${ODOO_WORKERS}|${ODOO_WORKERS:-2}|g" "$CONFIG_FILE"
    sed -i "s|\${ODOO_MAX_CRON_THREADS}|${ODOO_MAX_CRON_THREADS:-1}|g" "$CONFIG_FILE"
    sed -i "s|\${ODOO_MASTER_PASSWORD}|${ODOO_MASTER_PASSWORD:-master123}|g" "$CONFIG_FILE"
    sed -i "s|\${ODOO_LOG_LEVEL}|${ODOO_LOG_LEVEL:-info}|g" "$CONFIG_FILE"
    sed -i "s|\${EMAIL_FROM}|${EMAIL_FROM:-}|g" "$CONFIG_FILE"
    sed -i "s|\${SMTP_SERVER}|${SMTP_SERVER:-}|g" "$CONFIG_FILE"
    sed -i "s|\${SMTP_PORT}|${SMTP_PORT:-587}|g" "$CONFIG_FILE"
    sed -i "s|\${SMTP_USER}|${SMTP_USER:-}|g" "$CONFIG_FILE"
    sed -i "s|\${SMTP_PASSWORD}|${SMTP_PASSWORD:-}|g" "$CONFIG_FILE"
    sed -i "s|\${REDIS_HOST}|${REDIS_HOST:-redis}|g" "$CONFIG_FILE"
    sed -i "s|\${REDIS_PORT}|${REDIS_PORT:-6379}|g" "$CONFIG_FILE"
    sed -i "s|\${REDIS_PASSWORD}|${REDIS_PASSWORD:-}|g" "$CONFIG_FILE"
    sed -i "s|\${REDIS_DB}|${REDIS_DB:-0}|g" "$CONFIG_FILE"
fi

log_info "Configuration written to $CONFIG_FILE"

# --------------------------------------------
# Wait for database (Supabase) to be ready
# --------------------------------------------
log_info "Waiting for database at ${DB_HOST}:${DB_PORT}..."

MAX_RETRIES=30
RETRY=0
until pg_isready -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" -d "${DB_NAME}" > /dev/null 2>&1; do
    RETRY=$((RETRY + 1))
    if [ $RETRY -ge $MAX_RETRIES ]; then
        log_error "Database not ready after $MAX_RETRIES attempts"
        exit 1
    fi
    log_info "Database not ready, waiting... (attempt $RETRY/$MAX_RETRIES)"
    sleep 2
done

log_info "Database is ready!"

# --------------------------------------------
# Initialize / Migrate Database
# --------------------------------------------
if [ "${ODOO_INIT_DB:-true}" = "true" ]; then
    log_info "Initializing database ${ODOO_DATABASE:-odoo}..."

    # Check if database exists
    if psql -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" -d "${DB_NAME}" -lqt 2>/dev/null | cut -d \| -f 1 | grep -qw "${ODOO_DATABASE:-odoo}"; then
        log_info "Database ${ODOO_DATABASE:-odoo} exists, running migrations..."
        exec "$ODOO_BIN" --config="$CONFIG_FILE" --database="${ODOO_DATABASE:-odoo}" --update=all --stop-after-init
    else
        log_info "Database ${ODOO_DATABASE:-odoo} does not exist, creating..."
        exec "$ODOO_BIN" --config="$CONFIG_FILE" --database="${ODOO_DATABASE:-odoo}" --init=base,crm,sale,account,stock,purchase,project,hr,website,website_sale --stop-after-init
    fi
else
    log_info "Skipping database initialization (ODOO_INIT_DB=false)"
fi

# --------------------------------------------
# Start Odoo Server
# --------------------------------------------
log_info "Starting Odoo server..."
exec "$ODOO_BIN" --config="$CONFIG_FILE" "$@"