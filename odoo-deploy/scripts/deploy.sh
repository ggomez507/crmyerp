#!/bin/bash
# ============================================
# Deploy Script for Odoo 17.0 on Supabase + Cloudflare
# Usage: ./scripts/deploy.sh [dev|prod]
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
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Configuration
ENV_FILE="../config/.env"
COMPOSE_FILE="docker/docker-compose.yml"
MODE="${1:-prod}"

# --------------------------------------------
# Validate Environment
# --------------------------------------------
log_info "Starting Odoo deployment (mode: $MODE)..."

if [ ! -f "$ENV_FILE" ]; then
    log_error "Environment file not found: $ENV_FILE"
    log_info "Copy config/.env.example to config/.env and fill in your values"
    exit 1
fi

# Load environment variables
set -a
source "$ENV_FILE"
set +a

# Validate required variables
REQUIRED_VARS=(
    "SUPABASE_DB_HOST"
    "SUPABASE_DB_PASSWORD"
    "CLOUDFLARE_TUNNEL_TOKEN"
    "CLOUDFLARE_DOMAIN"
    "ODOO_MASTER_PASSWORD"
)

for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        log_error "Required variable $var is not set in $ENV_FILE"
        exit 1
    fi
done

log_success "Environment variables validated"

# --------------------------------------------
# Check Docker
# --------------------------------------------
if ! command -v docker &> /dev/null; then
    log_error "Docker not installed"
    exit 1
fi

if ! docker info &> /dev/null; then
    log_error "Docker daemon not running"
    exit 1
fi

log_success "Docker is running"

# --------------------------------------------
# Run Supabase Migrations (if needed)
# --------------------------------------------
log_info "Checking Supabase connectivity..."
if command -v psql &> /dev/null; then
    export PGPASSWORD="$SUPABASE_DB_PASSWORD"
    if psql -h "$SUPABASE_DB_HOST" -p "${SUPABASE_DB_PORT:-5432}" -U "${SUPABASE_DB_USER:-postgres}" -d "${SUPABASE_DB_NAME:-postgres}" -c "SELECT 1;" > /dev/null 2>&1; then
        log_success "Supabase connection OK"
    else
        log_warn "Cannot connect to Supabase - migrations must be run manually in Dashboard"
    fi
else
    log_warn "psql not installed - run migrations manually in Supabase SQL Editor"
    log_info "Run: supabase/migrations/001_init_extensions.sql"
fi

# --------------------------------------------
# Build and Deploy
# --------------------------------------------
log_info "Building Docker image..."
docker-compose -f "$COMPOSE_FILE" build --parallel

log_info "Starting services..."
docker-compose -f "$COMPOSE_FILE" up -d

# --------------------------------------------
# Wait for Health Check
# --------------------------------------------
log_info "Waiting for Odoo to be healthy..."
MAX_WAIT=120
WAITED=0
while [ $WAITED -lt $MAX_WAIT ]; do
    if docker-compose -f "$COMPOSE_FILE" ps odoo | grep -q "healthy"; then
        log_success "Odoo is healthy!"
        break
    fi
    sleep 5
    WAITED=$((WAITED + 5))
    echo -n "."
done
echo ""

if [ $WAITED -ge $MAX_WAIT ]; then
    log_warn "Health check timeout - check logs: docker-compose -f $COMPOSE_FILE logs odoo"
fi

# --------------------------------------------
# Summary
# --------------------------------------------
log_success "Deployment complete!"
echo ""
echo "========================================="
echo "  Access Points:"
echo "========================================="
echo "  Local:      http://localhost:8069"
echo "  Production: https://$CLOUDFLARE_DOMAIN"
echo "  Database:   $SUPABASE_DB_HOST"
echo ""
echo "  Credentials:"
echo "  Admin User: admin"
echo "  Admin Pass: (set in ODOO_ADMIN_PASSWORD)"
echo "  Master Pass: (set in ODOO_MASTER_PASSWORD)"
echo ""
echo "  Useful Commands:"
echo "  Logs:       docker-compose -f $COMPOSE_FILE logs -f odoo"
echo "  Shell:      docker exec -it odoo-app bash"
echo "  Stop:       docker-compose -f $COMPOSE_FILE down"
echo "  Restart:    docker-compose -f $COMPOSE_FILE restart odoo"
echo "========================================="