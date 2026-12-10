# -*- coding: utf-8 -*-
# Part of Mi Empresa. See LICENSE file for full copyright and licensing details.

{
    'name': 'Mi Empresa Base',
    'version': '17.0.1.0.0',
    'category': 'Customizations',
    'summary': 'Base customizations for Mi Empresa',
    'description': """
        Módulo base con personalizaciones específicas de la empresa:
        - Campos personalizados en res.partner
        - Configuración de secuencia de documentos
        - Parámetros de empresa
    """,
    'author': 'Mi Empresa',
    'website': 'https://www.miempresa.com',
    'depends': [
        'base',
        'contacts',
        'mail',
    ],
    'data': [
        'security/ir.model.access.csv',
        'data/sequence_data.xml',
        'views/res_config_settings_views.xml',
        'views/res_partner_views.xml',
    ],
    'demo': [
        'data/demo_data.xml',
    ],
    'installable': True,
    'auto_install': False,
    'application': False,
    'license': 'LGPL-3',
}