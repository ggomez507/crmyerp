# 🚀 Odoo 17.0 Deployment Package for Supabase + Cloudflare

**Listo para entregar a tu amigo** - Solo necesita sus credenciales de Supabase y Cloudflare.

---

## 📦 Estructura del Proyecto

```
odoo-deploy/
├── 📁 config/                 # Configuración y plantillas
│   ├── .env.example           # Variables de entorno (COPIAR A .env)
│   └── odoo.conf.template     # Configuración Odoo (templated)
├── 📁 docker/                 # Docker deployment
│   ├── Dockerfile             # Multi-stage build optimizado
│   ├── docker-compose.yml     # Orquestación completa
│   └── entrypoint.sh          # Entrypoint inteligente
├── 📁 supabase/               # Migraciones Supabase
│   └── migrations/
│       ├── 001_init_extensions.sql
│       └── 002_create_odoo_database.sql
├── 📁 cloudflare/             # Configuración Cloudflare Tunnel
│   └── tunnel-config.yml
├── 📁 mcp/                    # Configuración MCP para tu amigo
│   └── mcp-config.json
├── 📁 scripts/                # Scripts de utilidad
│   ├── deploy.sh              # Deploy automatizado
│   ├── backup.sh              # Backup de BD
│   └── migrate.sh             # Migraciones Odoo
└── 📁 docs/                   # Documentación
    ├── SUPABASE_SETUP.md
    ├── CLOUDFLARE_SETUP.md
    └── MCP_GUIDE.md
```

---

## 🎯 Inicio Rápido (Para tu amigo)

### 1. Prerrequisitos
- **Docker Desktop** instalado y corriendo
- **Cuenta Supabase** (gratis en supabase.com)
- **Cuenta Cloudflare** (gratis en cloudflare.com)
- **Node.js** (para MCP servers)

### 2. Configuración (5 minutos)

```bash
# 1. Clonar/recibir la carpeta odoo-deploy
cd odoo-deploy

# 2. Copiar y editar variables de entorno
cp config/.env.example config/.env
# Editar config/.env con TUS credenciales (ver abajo)

# 3. Ejecutar migraciones en Supabase (via Dashboard SQL Editor)
# Copiar contenido de supabase/migrations/001_init_extensions.sql
# Pegar y ejecutar en Supabase > SQL Editor

# 4. Levantar todo
docker-compose -f docker/docker-compose.yml up -d
```

### 3. Acceder a Odoo
- **Local**: http://localhost:8069
- **Producción**: https://tu-dominio.com (via Cloudflare Tunnel)

---

## 🔑 Variables Requeridas (.env)

| Variable | Dónde obtenerla | Ejemplo |
|----------|-----------------|---------|
| `SUPABASE_DB_HOST` | Supabase > Settings > Database | `db.abc123.supabase.co` |
| `SUPABASE_DB_PASSWORD` | Supabase > Settings > Database | `tu-password` |
| `SUPABASE_DB_NAME` | Default: `postgres` | `postgres` |
| `SUPABASE_DB_USER` | Default: `postgres` | `postgres` |
| `CLOUDFLARE_TUNNEL_TOKEN` | Cloudflare Zero Trust > Tunnels | `eyJhIjoi...` |
| `CLOUDFLARE_DOMAIN` | Tu dominio en Cloudflare | `odoo.tudominio.com` |
| `ODOO_ADMIN_PASSWORD` | Tu elección | `admin123` |
| `ODOO_MASTER_PASSWORD` | Tu elección (seguro!) | `master-seguro-2024` |

---

## 🗄️ Configuración Supabase (Paso a paso)

### 1. Crear Proyecto
1. Ir a [supabase.com](https://supabase.com) → New Project
2. Nombre: `odoo-erp`
3. Password de BD: **guardar bien!**
4. Región: más cercana a tus usuarios

### 2. Ejecutar Migraciones
En **SQL Editor** de Supabase:
```sql
-- Copiar y pegar supabase/migrations/001_init_extensions.sql
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
-- ...etc
```

### 3. Obtener Credenciales
- **Settings > Database** → Connection Info
- Host, Port, User, Password, Database name

### 4. (Opcional) Connection Pooling
- Settings > Database > Connection Pooling
- Mode: Transaction
- Pool size: 20 (para Odoo workers)

---

## ☁️ Configuración Cloudflare Tunnel

### 1. Crear Tunnel
1. [Cloudflare Zero Trust](https://dash.cloudflare.com/) > Networks > Tunnels
2. Create a tunnel → Name: `odoo-erp`
3. **Copy el Token** → Pegar en `.env` como `CLOUDFLARE_TUNNEL_TOKEN`

### 2. Configurar Ingress (via Dashboard o config.yml)
- Hostname: `odoo.tudominio.com`
- Service: `http://odoo:8069`
- Paths adicionales: `/longpolling/*` → `http://odoo:8071`, `/websocket/*` → `http://odoo:8072`

### 3. DNS
- Automático si usas Cloudflare como nameserver
- Si no: crear CNAME `odoo` → `<tunnel-id>.cfargotunnel.com` (Proxied: ON)

---

## 🤖 MCP para tu Amigo (Despliegue Automatizado)

Tu amigo puede usar **MCP (Model Context Protocol)** para desplegar todo desde su IDE/Chat:

### Configurar MCP Servers
```bash
# Supabase MCP
npx -y @supabase/mcp-server
# Requiere: SUPABASE_ACCESS_TOKEN (Personal Access Token)

# Cloudflare MCP
npx -y @cloudflare/mcp-server
# Requiere: CLOUDFLARE_API_TOKEN (API Token con permisos Zone/Tunnel)
```

### Workflows Disponibles (en mcp/mcp-config.json)
- `deploy` - Despliegue completo (BD + Docker + Tunnel + DNS)
- `migrate` - Ejecutar migraciones Odoo
- `backup` - Backup de base de datos

---

## 🐳 Comandos Docker Útiles

```bash
# Ver logs
docker-compose -f docker/docker-compose.yml logs -f odoo

# Entrar al contenedor
docker exec -it odoo-app bash

# Ejecutar migraciones Odoo manualmente
docker exec -it odoo-app odoo --config=/etc/odoo/odoo.conf -d odoo --update=all --stop-after-init

# Backup BD
docker exec -it odoo-app pg_dump -h $SUPABASE_DB_HOST -U postgres odoo > backup.sql

# Restart solo Odoo
docker-compose -f docker/docker-compose.yml restart odoo

# Parar todo
docker-compose -f docker/docker-compose.yml down

# Parar y borrar volúmenes (CUIDADO: borra datos!)
docker-compose -f docker/docker-compose.yml down -v
```

---

## 📋 Módulos Odoo Pre-instalados

El `entrypoint.sh` instala automáticamente:
- **base** - Framework core
- **crm** - CRM (Leads, Oportunidades, Pipeline)
- **sale** - Ventas (Cotizaciones, Pedidos)
- **account** - Contabilidad
- **stock** - Inventario
- **purchase** - Compras
- **project** - Proyectos
- **hr** - Recursos Humanos
- **website** - Sitio Web
- **website_sale** - E-commerce

Para agregar más: editar `--init=` en `entrypoint.sh` o `--update=` en migraciones.

---

## 🔧 Personalización

### Agregar Módulos Propios
```bash
# 1. Crear carpeta
mkdir -p docker/custom-addons/mi_modulo

# 2. Agregar __manifest__.py y código

# 3. Reiniciar Odoo y actualizar lista de apps
```

### Cambiar Configuración
Editar `config/odoo.conf.template` y reconstruir:
```bash
docker-compose -f docker/docker-compose.yml build --no-cache odoo
docker-compose -f docker/docker-compose.yml up -d odoo
```

---

## 🚨 Troubleshooting

| Problema | Solución |
|----------|----------|
| `pg_isready` falla | Verificar `SUPABASE_DB_HOST` y password en `.env` |
| Tunnel no conecta | Verificar token Cloudflare y que `cloudflared` corra |
| Odoo no inicia | `docker logs odoo-app` para ver error |
| Migración falla | Ejecutar manualmente: `docker exec -it odoo-app odoo -d odoo --update=all --stop-after-init` |
| Memoria llena | Aumentar `limit_memory_hard` en `odoo.conf.template` |

---

## 📚 Documentación Adicional

- `docs/SUPABASE_SETUP.md` - Guía detallada Supabase
- `docs/CLOUDFLARE_SETUP.md` - Guía detallada Cloudflare Tunnel
- `docs/MCP_GUIDE.md` - Usar MCP para despliegue automatizado

---

## 🔒 Seguridad (IMPORTANTE)

1. **NUNCA** commitear `.env` a git
2. Cambiar `ODOO_MASTER_PASSWORD` por algo seguro
3. En producción: `list_db = False` en odoo.conf
4. Usar Cloudflare Access Policies para restringir acceso admin
5. Habilitar 2FA en Supabase y Cloudflare

---

## 📞 Soporte

- **Odoo Docs**: https://www.odoo.com/documentation/17.0/
- **Supabase Docs**: https://supabase.com/docs
- **Cloudflare Tunnel**: https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/

---

**¡Listo para entregar!** 🎁 Tu amigo solo necesita editar `config/.env` y ejecutar `docker-compose up -d`.