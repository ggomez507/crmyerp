# -*- coding: utf-8 -*-
# Part of Mi Empresa. See LICENSE file for full copyright and licensing details.

{
    'name': 'Mi Empresa Ventas',
    'version': '17.0.1.0.0',
    'category': 'Sales',
    'summary': 'Sales customizations for Mi Empresa',
    'description': """
        Extensiones de Ventas específicas:
        - Workflow de cotización personalizado
        - Campos extra en sale.order
        - Plantillas de correo personalizadas
        - Reportes de facturación
        - Integración con facturación electrónica
    """,
    'author': 'Mi Empresa',
    'website': 'https://www.miempresa.com',
    'depends': [
        'sale',
        'sale_management',
        'account',
        'account_invoicing',
        'mi_empresa_base',
    ],
    'data': [
        'security/sale_security.xml',
        'security/ir.model.access.csv',
        'data/sale_workflow_data.xml',
        'views/sale_order_views.xml',
        'views/sale_order_line_views.xml',
        'report/sale_report_views.xml',
        'wizard/sale_wizard_views.xml',
    ],
    'installable': True,
    'auto_install': False,
    'application': False,
    'license': 'LGPL-3',
}