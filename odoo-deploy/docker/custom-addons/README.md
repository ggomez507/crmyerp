# Custom Addons para Mi Empresa

Esta carpeta contiene módulos personalizados que se montan automáticamente en `/mnt/extra-addons` dentro del contenedor Docker.

## Estructura

```
custom-addons/
├── mi_empresa_base/          # Configuración base y partner
│   ├── models/
│   │   ├── __init__.py
│   │   └── res_partner.py    # Campos extra en res.partner
│   ├── views/
│   │   ├── res_partner_views.xml
│   │   └── res_config_settings_views.xml
│   ├── data/
│   │   └── sequence_data.xml
│   ├── security/
│   │   └── ir.model.access.csv
│   └── __manifest__.py
│
├── mi_empresa_crm/           # Extensiones CRM
│   ├── models/
│   │   ├── __init__.py
│   │   ├── crm_lead.py       # Campos extra en leads
│   │   └── crm_stage.py      # Configuración avanzada etapas
│   ├── views/
│   │   └── crm_stage_views.xml
│   ├── data/
│   │   └── crm_stage_data.xml  # Etapas personalizadas
│   ├── security/
│   │   └── ir.model.access.csv
│   └── __manifest__.py
│
├── mi_empresa_ventas/        # Extensiones Ventas
│   ├── models/
│   │   ├── __init__.py
│   │   └── sale_order.py     # Workflow aprobación, comisiones
│   ├── views/
│   │   └── sale_order_views.xml
│   ├── security/
│   │   └── ir.model.access.csv
│   └── __manifest__.py
│
└── README.md
```

## Instalación Automática

Los módulos se instalan automáticamente al iniciar el contenedor porque:
1. Se montan en `/mnt/extra-addons`
2. El `entrypoint.sh` incluye `--init=base,crm,sale,...`
3. Odoo detecta los módulos en `addons_path`

## Para tu amigo: Agregar sus propios módulos

```bash
# 1. Crear estructura
mkdir -p docker/custom-addons/su_modulo/{models,views,security,data,wizard,report,static}

# 2. Crear __manifest__.py mínimo
{
    'name': 'Su Módulo',
    'version': '17.0.1.0.0',
    'depends': ['base'],
    'data': ['views/su_modelo_views.xml'],
    'installable': True,
}

# 3. Reiniciar Odoo
docker-compose -f docker/docker-compose.yml restart odoo

# 4. En Odoo: Apps → Update Apps List → Buscar "Su Módulo" → Install
```

## Módulos Incluidos

### mi_empresa_base
- **res.partner**: Código cliente, tipo cliente, vendedor, límite crédito, días crédito
- **Secuencias**: COT-2024-XXXXX, FAC-2024-XXXXXX
- **Configuración**: Parámetros en Ajustes → Configuración Mi Empresa

### mi_empresa_crm
- **crm.lead**: Origen, campaña, presupuesto estimado, competidor, probabilidad manual
- **crm.stage**: Requiere cotización, días máximos, acciones automáticas
- **Etapas predefinidas**: Nuevo → Calificación → Propuesta → Negociación → Ganado/Perdido

### mi_empresa_ventas
- **sale.order**: Tipo venta, vendedor secundario, comisiones, aprobación por importe
- **Workflow**: Órdenes > 50,000 requieren aprobación gerente
- **sale.order.line**: Margen estimado, descuento máximo

## Personalización

Para adaptar a la empresa de tu amigo:

1. **Cambiar nombres**: Buscar/reemplazar `mi_empresa` → `su_empresa`
2. **Ajustar límites**: Modificar `LIMITE_APROBACION` en `sale_order.py`
3. **Agregar campos**: Seguir patrón en `res_partner.py` / `crm_lead.py`
4. **Cambiar etapas**: Editar `crm_stage_data.xml`
5. **Traducir**: Agregar archivos `.po` en `i18n/`

## Desarrollo

```bash
# Ver logs del módulo
docker exec -it odoo-app grep "mi_empresa" /var/log/odoo/odoo.log

# Actualizar módulo específico
docker exec -it odoo-app odoo --config=/etc/odoo/odoo.conf -d odoo --update=mi_empresa_base --stop-after-init

# Shell para debug
docker exec -it odoo-app python3 -c "
import odoo
odoo.tools.config.parse_config(['-c', '/etc/odoo/odoo.conf'])
registry = odoo.registry('odoo')
with registry.cursor() as cr:
    env = odoo.api.Environment(cr, 1, {})
    print(env['res.partner'].search_count([]))
"
```