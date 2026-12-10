# Odoo 17.0 Dockerfile for Supabase + Cloudflare Deployment
# Multi-stage build for smaller production image

# ============================================
# STAGE 1: Builder - Install dependencies
# ============================================
FROM python:3.11-slim AS builder

# Install system dependencies for building Python packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libc-dev \
    libpq-dev \
    libxml2-dev \
    libxslt1-dev \
    libldap2-dev \
    libsasl2-dev \
    libjpeg-dev \
    libpng-dev \
    libfreetype6-dev \
    zlib1g-dev \
    git \
    && rm -rf /var/lib/apt/lists/*

# Create virtual environment
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Upgrade pip and install wheel
RUN pip install --no-cache-dir --upgrade pip setuptools wheel

# Install Python dependencies
COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt

# Install psycopg2-binary (pre-compiled for Linux)
RUN pip install --no-cache-dir psycopg2-binary

# ============================================
# STAGE 2: Runtime - Minimal production image
# ============================================
FROM python:3.11-slim AS runtime

# Install runtime dependencies only
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    libxml2 \
    libxslt1.1 \
    libldap-2.5-0 \
    libsasl2-2 \
    libjpeg62-turbo \
    libpng16-16 \
    libfreetype6 \
    zlib1g \
    fonts-dejavu-core \
    fonts-liberation2 \
    wkhtmltopdf \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Copy virtual environment from builder
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Create odoo user
RUN groupadd -r odoo && useradd -r -g odoo -d /var/lib/odoo -s /bin/bash odoo

# Create directories
RUN mkdir -p /var/lib/odoo /etc/odoo /var/log/odoo /mnt/extra-addons \
    && chown -R odoo:odoo /var/lib/odoo /etc/odoo /var/log/odoo /mnt/extra-addons

# Copy Odoo source code
COPY --chown=odoo:odoo . /usr/lib/python3/dist-packages/odoo

# Create symlink for odoo-bin
RUN ln -sf /usr/lib/python3/dist-packages/odoo/odoo-bin /usr/local/bin/odoo

# Switch to odoo user
USER odoo

# Expose ports
EXPOSE 8069 8071 8072

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8069/web/health || exit 1

# Default command (overridden by docker-compose)
CMD ["odoo", "--config=/etc/odoo/odoo.conf"]