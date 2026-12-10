# Cloudflare Tunnel Setup Guide for Odoo 17.0

## Overview

Cloudflare Tunnel (formerly Argo Tunnel) creates a secure, encrypted connection between your Odoo server and Cloudflare's edge network - **no open ports needed** on your server!

## 1. Prerequisites

- **Cloudflare Account** (free at cloudflare.com)
- **Domain** managed by Cloudflare (or add your domain to Cloudflare)
- **Odoo running** on port 8069 (locally or on server)

## 2. Add Domain to Cloudflare

If not already done:
1. Go to [dash.cloudflare.com](https://dash.cloudflare.com)
2. Click **"Add a Site"**
3. Enter your domain (e.g., `tudominio.com`)
4. Choose **Free** plan
5. **Update nameservers** at your registrar to Cloudflare's

Wait for DNS propagation (usually 5-30 minutes).

## 3. Create Cloudflare Tunnel

### Option A: Via Dashboard (Recommended)

1. Go to **Zero Trust** → **Networks** → **Tunnels**
2. Click **"Create a tunnel"**
3. Choose **"Cloudflared"** (not "TryCloudflare")
4. Name: `odoo-erp`
5. Click **"Save tunnel"**

### Option B: Via CLI (for automation)

```bash
# Install cloudflared
# Windows: scoop install cloudflared
# Mac: brew install cloudflared
# Linux: download from GitHub

# Login
cloudflared tunnel login

# Create tunnel
cloudflared tunnel create odoo-erp

# Get tunnel ID (save this!)
# Example output: Created tunnel odoo-erp with id abc123-def456-ghi789
```

## 4. Configure Tunnel Ingress Rules

### Via Dashboard (Easiest)

1. In **Zero Trust → Networks → Tunnels**, click your tunnel
2. Click **"Configure"** → **"Public Hostname"** tab
3. Add these entries:

| Subdomain | Domain | Path | Service | Type |
|-----------|--------|------|---------|------|
| `odoo` | `tudominio.com` | (empty) | `http://localhost:8069` | HTTP |
| `odoo` | `tudominio.com` | `/longpolling/*` | `http://localhost:8071` | HTTP |
| `odoo` | `tudominio.com` | `/websocket/*` | `http://localhost:8072` | HTTP |

4. Click **"Save"**

### Via Config File (For Docker/Production)

Create `config.yml`:

```yaml
tunnel: YOUR_TUNNEL_ID
credentials-file: /home/user/.cloudflared/YOUR_TUNNEL_ID.json

ingress:
  # Main Odoo
  - hostname: odoo.tudominio.com
    service: http://odoo:8069
    originRequest:
      connectTimeout: 30s
      keepAliveTimeout: 90s
      noTLSVerify: true

  # Longpolling (chat, notifications)
  - hostname: odoo.tudominio.com
    path: /longpolling/*
    service: http://odoo:8071
    originRequest:
      connectTimeout: 30s

  # WebSocket (POS, real-time)
  - hostname: odoo.tudominio.com
    path: /websocket/*
    service: http://odoo:8072
    originRequest:
      connectTimeout: 30s

  # Health check
  - hostname: odoo.tudominio.com
    path: /web/health
    service: http://odoo:8069

  # Catch-all (block)
  - service: http_status:404
```

Run tunnel:
```bash
cloudflared tunnel --config config.yml run odoo-erp
```

## 5. Get Tunnel Token (For Docker)

1. In **Zero Trust → Networks → Tunnels**, click your tunnel
2. Click **"Token"** button (or "Configure via Docker")
3. **Copy the token** - it looks like: `eyJhIjoi...`
4. Add to `.env`:
```env
CLOUDFLARE_TUNNEL_TOKEN=eyJhIjoi...
CLOUDFLARE_DOMAIN=odoo.tudominio.com
```

## 6. DNS Configuration

### Automatic (if domain on Cloudflare)
- Dashboard creates CNAME records automatically
- Check **DNS → Records** - you should see:
  - `odoo` CNAME `abc123.cfargotunnel.com` (Proxied: ✅)

### Manual (if external DNS)
Create CNAME record:
```
Type: CNAME
Name: odoo
Target: YOUR_TUNNEL_ID.cfargotunnel.com
Proxy: Proxied (Orange cloud)
TTL: Auto
```

## 7. SSL/TLS Settings

Go to **SSL/TLS → Overview**:
- **Encryption Mode**: **Full (Strict)** - Requires valid cert on origin
- **Or**: **Full** - Self-signed cert OK on origin

For Odoo with Tunnel, use **Full** (not Strict) since we use `noTLSVerify: true` internally.

## 8. Access Policies (Security!)

Restrict who can access your Odoo:

### Option A: Email Allowlist
1. **Zero Trust → Access → Applications**
2. **"Add an application"** → **Self-hosted**
3. Application Domain: `odoo.tudominio.com`
4. **Policy**: "Allow" → **Emails ending in** → `@tuempresa.com`

### Option B: Zero Trust Network (ZTNA)
1. Install **WARP client** on team devices
2. Create **Gateway** policies
3. Only WARP-connected devices can access

### Option C: Service Auth (for APIs)
```yaml
# In tunnel config
ingress:
  - hostname: odoo.tudominio.com
    service: http://odoo:8069
    originRequest:
      httpHostHeader: odoo.tudominio.com
    # Add JWT validation for API endpoints
```

## 9. Test Your Setup

```bash
# Test local
curl http://localhost:8069/web/health

# Test via tunnel
curl https://odoo.tudominio.com/web/health

# Should return: {"status": "ok"}
```

## 10. Run as Service (Production)

### Linux (systemd)
```bash
# Install as service
sudo cloudflared service install --config /etc/cloudflared/config.yml

# Start
sudo systemctl start cloudflared
sudo systemctl enable cloudflared

# Logs
sudo journalctl -u cloudflared -f
```

### Windows (NSSM)
```powershell
# Install NSSM
# nssm install Cloudflared "C:\path\cloudflared.exe" "tunnel --config C:\path\config.yml run odoo-erp"
# nssm start Cloudflared
```

### Docker (Already in docker-compose.yml)
```yaml
cloudflared:
  image: cloudflare/cloudflared:latest
  command: tunnel --no-autoupdate run --token ${CLOUDFLARE_TUNNEL_TOKEN}
  restart: unless-stopped
```

## 11. Monitoring & Logs

### Dashboard
- **Zero Trust → Networks → Tunnels** → Click tunnel → **Analytics**
- See: Requests, bandwidth, errors, latency

### Logs
```bash
# Local
cloudflared tunnel run --loglevel debug odoo-erp

# Docker
docker logs -f odoo-cloudflared
```

## 12. Troubleshooting

| Issue | Solution |
|-------|----------|
| `502 Bad Gateway` | Odoo not running on port 8069; check `docker ps` |
| `522 Connection Timeout` | Tunnel can't reach Odoo; check service name/port in ingress |
| `523 Origin Unreachable` | DNS not propagated; wait or check CNAME |
| `ERR_SSL_VERSION_OR_CIPHER_MISMATCH` | Change SSL mode to "Full" (not Strict) |
| Tunnel won't start | Check token valid; `cloudflared tunnel list` |
| WebSocket not working | Add `/websocket/*` ingress rule |

## 13. Advanced: Multiple Environments

Use tunnel config for staging/prod:

```yaml
# config-staging.yml
tunnel: STAGING_TUNNEL_ID
ingress:
  - hostname: odoo-staging.tudominio.com
    service: http://odoo-staging:8069
```

```yaml
# config-prod.yml
tunnel: PROD_TUNNEL_ID
ingress:
  - hostname: odoo.tudominio.com
    service: http://odoo-prod:8069
```

Run with: `cloudflared tunnel --config config-prod.yml run`

## 14. Cost

- **Tunnel**: FREE (unlimited)
- **Zero Trust**: FREE up to 50 users
- **Access**: FREE up to 50 users
- **WARP**: FREE for teams

No additional cost for standard usage!

---

## Quick Checklist for Your Friend

- [ ] Domain added to Cloudflare
- [ ] Tunnel created in Zero Trust
- [ ] Ingress rules configured (3 entries)
- [ ] Tunnel token copied to `.env`
- [ ] DNS shows CNAME (Proxied)
- [ ] SSL mode: "Full"
- [ ] Access policy configured (optional but recommended)
- [ ] Test: `curl https://odoo.tudominio.com/web/health`

**¡Listo!** Tu amigo tendrá Odoo accesible en `https://odoo.sudominio.com` sin abrir puertos.