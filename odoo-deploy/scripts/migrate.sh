#!/bin/bash
# ============================================
# Migration Script for Odoo 17.0
# Usage: ./scripts/migrate.sh [modules]
# ============================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Load environment
ENV_FILE="../config/.env"
if [ ! -f "$ENV_FILE" ]; then
    log_error "Environment file not found: $ENV_FILE"
    exit 1
fi

set -a
source "$ENV_FILE"
set +a

# Modules to update (default: all)
MODULES="${1:-all}"
DB_NAME="${ODOO_DATABASE:-odoo}"

log_info "Running Odoo migration for database: $DB_NAME"
log_info "Modules: $MODULES"

# Check if container is running
if ! docker ps | grep -q odoo-app; then
    log_error "Odoo container not running. Start with: docker-compose -f docker/docker-compose.yml up -d"
    exit 1
fi

# Run migration
log_info "Executing migration..."
docker exec -it odoo-app odoo \
    --config=/etc/odoo/odoo.conf \
    --database="$DB_NAME" \
    --update="$MODULES" \
    --stop-after-init \
    --log-level=info

log_success "Migration completed successfully!"
log_info "Restarting Odoo to apply changes..."
docker restart odoo-app

log_success "Odoo restarted. Changes applied."