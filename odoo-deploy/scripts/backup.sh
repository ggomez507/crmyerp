#!/bin/bash
# ============================================
# Backup Script for Odoo Database on Supabase
# Usage: ./scripts/backup.sh [output_file]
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

# Output file
OUTPUT_FILE="${1:-odoo_backup_$(date +%Y%m%d_%H%M%S).sql}"

log_info "Starting backup of database: ${ODOO_DATABASE:-odoo}"
log_info "Output file: $OUTPUT_FILE"

# Check if running in container or locally
if [ -f /.dockerenv ]; then
    # Inside container
    log_info "Running inside container..."
    pg_dump -h "$SUPABASE_DB_HOST" -p "${SUPABASE_DB_PORT:-5432}" \
        -U "${SUPABASE_DB_USER:-postgres}" -d "${ODOO_DATABASE:-odoo}" \
        --no-owner --no-privileges --clean --if-exists \
        > "$OUTPUT_FILE"
else
    # Outside - use docker exec
    log_info "Running via docker exec..."
    docker exec -i odoo-app pg_dump \
        -h "$SUPABASE_DB_HOST" -p "${SUPABASE_DB_PORT:-5432}" \
        -U "${SUPABASE_DB_USER:-postgres}" -d "${ODOO_DATABASE:-odoo}" \
        --no-owner --no-privileges --clean --if-exists \
        > "$OUTPUT_FILE"
fi

# Compress
log_info "Compressing backup..."
gzip "$OUTPUT_FILE"

log_success "Backup completed: ${OUTPUT_FILE}.gz"
log_info "Size: $(du -h "${OUTPUT_FILE}.gz" | cut -f1)"

# Optional: Upload to Supabase Storage
if [ -n "$SUPABASE_STORAGE_BUCKET" ] && [ -n "$SUPABASE_SERVICE_ROLE_KEY" ]; then
    log_info "Uploading to Supabase Storage..."
    curl -X POST "https://${SUPABASE_DB_HOST%.supabase.co}.supabase.co/storage/v1/object/${SUPABASE_STORAGE_BUCKET}/backups/$(basename "${OUTPUT_FILE}.gz")" \
        -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE_KEY" \
        -H "Content-Type: application/gzip" \
        --data-binary @"${OUTPUT_FILE}.gz" \
        && log_success "Upload complete" || log_error "Upload failed"
fi