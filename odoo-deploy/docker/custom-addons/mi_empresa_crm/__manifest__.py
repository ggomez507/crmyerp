# -*- coding: utf-8 -*-
# Part of Mi Empresa. See LICENSE file for full copyright and licensing details.

{
    'name': 'Mi Empresa CRM',
    'version': '17.0.1.0.0',
    'category': 'Sales/CRM',
    'summary': 'CRM customizations for Mi Empresa',
    'description': """
        Extensiones CRM específicas:
        - Etapas de oportunidad personalizadas
        - Campos extra en leads/oportunidades
        - Reportes de ventas personalizados
        - Automatizaciones de seguimiento
    """,
    'author': 'Mi Empresa',
    'website': 'https://www.miempresa.com',
    'depends': [
        'crm',
        'sale',
        'sales_team',
        'mi_empresa_base',
    ],
    'data': [
        'security/crm_security.xml',
        'security/ir.model.access.csv',
        'data/crm_stage_data.xml',
        'data/crm_lost_reason_data.xml',
        'views/crm_lead_views.xml',
        'views/crm_stage_views.xml',
        'views/crm_team_views.xml',
        'report/crm_report_views.xml',
    ],
    'installable': True,
    'auto_install': False,
    'application': False,
    'license': 'LGPL-3',
}