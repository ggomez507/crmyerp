# MCP (Model Context Protocol) Guide for Odoo Deployment

## What is MCP?

MCP allows AI assistants (like Claude, Cursor, etc.) to interact with external services through standardized tools. Your friend can use MCP to deploy Odoo **entirely through chat** without touching the terminal!

## Supported MCP Servers

| Service | MCP Server | Purpose |
|---------|------------|---------|
| **Supabase** | `@supabase/mcp-server` | Database, migrations, backups |
| **Cloudflare** | `@cloudflare/mcp-server` | Tunnel, DNS, Access policies |
| **Docker** | Built-in | Container management |
| **GitHub** | `@github/mcp-server` | Repo, actions, secrets |

---

## Setup for Your Friend

### 1. Install MCP Servers (One-time)

```bash
# Supabase MCP
npx -y @supabase/mcp-server

# Cloudflare MCP
npx -y @cloudflare/mcp-server

# GitHub MCP (optional)
npx -y @github/mcp-server
```

### 2. Get Required Tokens

#### Supabase Access Token
1. Go to [supabase.com/dashboard/account/tokens](https://supabase.com/dashboard/account/tokens)
2. Generate **Personal Access Token**
3. Scopes: `database`, `project`, `storage`
4. Save as `SUPABASE_ACCESS_TOKEN`

#### Cloudflare API Token
1. Go to [dash.cloudflare.com/profile/api-tokens](https://dash.cloudflare.com/profile/api-tokens)
2. Create Token → **Custom token**
3. Permissions:
   - Zone → Zone → Read
   - Zone → DNS → Edit
   - Account → Cloudflare Tunnel → Edit
   - Account → Access → Edit
4. Save as `CLOUDFLARE_API_TOKEN`

#### GitHub Token (optional)
1. GitHub → Settings → Developer settings → Personal access tokens
2. Scopes: `repo`, `workflow`, `admin:repo_hook`
3. Save as `GITHUB_TOKEN`

### 3. Configure MCP Client

#### For Claude Desktop
Edit `~/Library/Application Support/Claude/claude_desktop_config.json` (Mac) or `%APPDATA%\Claude\claude_desktop_config.json` (Windows):

```json
{
  "mcpServers": {
    "supabase": {
      "command": "npx",
      "args": ["-y", "@supabase/mcp-server"],
      "env": {
        "SUPABASE_ACCESS_TOKEN": "your-token-here",
        "SUPABASE_PROJECT_REF": "your-project-ref"
      }
    },
    "cloudflare": {
      "command": "npx",
      "args": ["-y", "@cloudflare/mcp-server"],
      "env": {
        "CLOUDFLARE_API_TOKEN": "your-token-here",
        "CLOUDFLARE_ACCOUNT_ID": "your-account-id"
      }
    },
    "docker": {
      "command": "docker",
      "args": ["mcp"]
    }
  }
}
```

#### For Cursor
Add to Cursor Settings → MCP → Add Server (same JSON format)

#### For VS Code (Cline/Roo)
Create `.cursor/mcp.json` in project root:
```json
{
  "mcpServers": {
    "supabase": { ... },
    "cloudflare": { ... },
    "docker": { ... }
  }
}
```

---

## Using MCP for Deployment

Once configured, your friend can just **chat** with their AI assistant:

### Example Conversation

> **User**: "Deploy Odoo to my Supabase project `abc123` with domain `odoo.midominio.com`"

> **AI**: Uses MCP to:
> 1. ✅ Check Supabase project status
> 2. ✅ Run required migrations (pg_trgm, unaccent, uuid-ossp)
> 3. ✅ Build Docker image
> 4. ✅ Start containers via docker-compose
> 5. ✅ Create Cloudflare Tunnel
> 6. ✅ Configure DNS record
> 7. ✅ Set up Access policy for `@suempresa.com`
> 8. ✅ Verify health check at `https://odoo.midominio.com/web/health`

> **Result**: "🎉 Odoo deployed! Access at https://odoo.midominio.com"

---

## Available MCP Tools

### Supabase Tools
```typescript
// Database
create_database({ name, region })
run_sql({ sql, database })
get_project_info()
list_tables({ schema })
create_migration({ name, sql })
apply_migration({ version })
get_logs({ service, lines })
manage_branching({ action, branch })

// Storage
upload_file({ bucket, path, file })
download_file({ bucket, path })
list_files({ bucket, folder })

// Auth
create_user({ email, password })
list_users()
```

### Cloudflare Tools
```typescript
// Tunnels
create_tunnel({ name, config })
configure_tunnel({ tunnel_id, config })
get_tunnel_status({ tunnel_id })
delete_tunnel({ tunnel_id })

// DNS
create_dns_record({ zone_id, type, name, content, proxied })
update_dns_record({ zone_id, record_id, ... })
list_dns_records({ zone_id })
delete_dns_record({ zone_id, record_id })

// Access
create_access_application({ name, domain, policies })
create_access_policy({ application_id, decision, include })
list_access_applications()

// Workers/Pages (bonus)
deploy_worker({ script, name })
deploy_pages({ dir, project_name })
```

### Docker Tools
```typescript
build_image({ context, dockerfile, tag, args })
run_container({ image, name, ports, env, volumes })
compose_up({ file, services, detach })
compose_down({ file, volumes })
view_logs({ container, lines, follow })
exec_command({ container, command })
inspect_container({ container })
```

---

## Workflows in mcp-config.json

The `mcp/mcp-config.json` defines reusable workflows:

### Deploy Workflow
```bash
# AI runs this automatically
mcp.run_workflow("deploy", {
  ODOO_DATABASE: "odoo",
  SUPABASE_REGION: "us-east-1",
  CLOUDFLARE_DOMAIN: "odoo.midominio.com"
})
```

### Migrate Workflow
```bash
# Update Odoo modules
mcp.run_workflow("migrate", {
  MODULES: "crm,sale,account"
})
```

### Backup Workflow
```bash
# Backup to Supabase Storage
mcp.run_workflow("backup", {})
```

---

## Step-by-Step for Your Friend

### First Time Setup (5 min)
1. **Install Docker Desktop** → Start it
2. **Create Supabase project** → Save password
3. **Add domain to Cloudflare** → Change nameservers
4. **Run MCP setup** (see above)

### Deploy via Chat (2 min)
```
User: "Here's my .env file values: [paste values]. Deploy Odoo now."

AI: [Runs full deploy workflow via MCP]

User: "Done! Odoo at https://odoo.midominio.com"
```

### Daily Operations via Chat
```
"Show me Odoo logs" → docker.view_logs
"Backup database" → supabase.run_sql + storage.upload
"Update CRM module" → docker.exec_command(odoo --update=crm)
"Add team member access" → cloudflare.create_access_policy
"Check tunnel status" → cloudflare.get_tunnel_status
```

---

## Security Best Practices

1. **Never share tokens in chat** - Use environment variables
2. **Use scoped tokens** - Minimum permissions needed
3. **Rotate tokens regularly** - Every 90 days
4. **Monitor MCP activity** - Check audit logs in Supabase/Cloudflare
5. **Revoke on offboarding** - Delete tokens when friend leaves

---

## Troubleshooting MCP

| Issue | Fix |
|-------|-----|
| "MCP server not found" | Restart AI client after config change |
| "Permission denied" | Check token scopes/permissions |
| "Project not found" | Verify `SUPABASE_PROJECT_REF` |
| "Tunnel token invalid" | Regenerate in Cloudflare dashboard |
| "Docker MCP not working" | Enable "Docker MCP" in Docker Desktop settings |

---

## Advanced: Custom MCP Server

If your friend wants a dedicated Odoo MCP server, they can create one:

```python
# odoo_mcp/server.py
from mcp.server import Server
from mcp.types import Tool

app = Server("odoo-deploy")

@app.tool()
async def deploy_odoo(config: dict) -> str:
    """Deploy Odoo with given config"""
    # Implementation here
    return "Deployed!"

@app.tool()
async def odoo_migrate(database: str, modules: str) -> str:
    """Run Odoo migrations"""
    return "Migrated!"

@app.tool()
async def odoo_backup(database: str) -> str:
    """Backup Odoo database"""
    return "Backed up!"
```

Then add to MCP config:
```json
"odoo-deploy": {
  "command": "python",
  "args": ["-m", "odoo_mcp.server"]
}
```

---

## Resources

- **MCP Spec**: https://modelcontextprotocol.io
- **Supabase MCP**: https://github.com/supabase/mcp-server
- **Cloudflare MCP**: https://github.com/cloudflare/mcp-server
- **Docker MCP**: https://docs.docker.com/desktop/mcp/

---

**Your friend is now ready to deploy and manage Odoo entirely through conversation!** 🤖✨