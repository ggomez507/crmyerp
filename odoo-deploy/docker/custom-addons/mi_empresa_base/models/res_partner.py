# -*- coding: utf-8 -*-
# Part of Mi Empresa. See LICENSE file for full copyright and licensing details.

from odoo import models, fields, api


class ResPartner(models.Model):
    _inherit = 'res.partner'

    # Campos personalizados para clientes
    x_codigo_cliente = fields.Char(
        string='Código Cliente',
        copy=False,
        index=True,
        help='Código único de cliente asignado automáticamente'
    )

    x_tipo_cliente = fields.Selection([
        ('potencial', 'Potencial'),
        ('nuevo', 'Nuevo'),
        ('activo', 'Activo'),
        ('vip', 'VIP'),
        ('inactivo', 'Inactivo'),
    ], string='Tipo de Cliente', default='potencial', tracking=True)

    x_vendedor_id = fields.Many2one(
        'res.users',
        string='Vendedor Asignado',
        tracking=True,
        domain="[('groups_id', 'in', [ref('sales_team.group_sale_salesman')])]"
    )

    x_limite_credito = fields.Monetary(
        string='Límite de Crédito',
        currency_field='currency_id',
        help='Límite máximo de crédito para este cliente'
    )

    x_dias_credito = fields.Integer(
        string='Días de Crédito',
        default=30,
        help='Días de crédito concedidos al cliente'
    )

    x_fecha_primer_contacto = fields.Date(
        string='Fecha Primer Contacto',
        help='Fecha del primer contacto comercial'
    )

    @api.model_create_multi
    def create(self, vals_list):
        for vals in vals_list:
            if not vals.get('x_codigo_cliente') and vals.get('customer_rank', 0) > 0:
                vals['x_codigo_cliente'] = self.env['ir.sequence'].next_by_code('res.partner.client') or 'CLI-NEW'
        return super().create(vals_list)