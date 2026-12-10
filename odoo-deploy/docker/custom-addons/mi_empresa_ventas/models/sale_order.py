# -*- coding: utf-8 -*-
# Part of Mi Empresa. See LICENSE file for full copyright and licensing details.

from odoo import models, fields, api


class SaleOrder(models.Model):
    _inherit = 'sale.order'

    # Campos extra para órdenes de venta
    x_tipo_venta = fields.Selection([
        ('standard', 'Estándar'),
        ('proyecto', 'Proyecto'),
        ('servicio', 'Servicio'),
        ('mantenimiento', 'Mantenimiento'),
        ('consultoria', 'Consultoría'),
    ], string='Tipo de Venta', default='standard', tracking=True)

    x_condiciones_pago = fields.Text(
        string='Condiciones de Pago Especiales',
        help='Condiciones de pago específicas para esta orden'
    )

    x_fecha_entrega_estimada = fields.Date(
        string='Fecha Entrega Estimada',
        help='Fecha estimada de entrega al cliente'
    )

    x_referencia_cliente = fields.Char(
        string='Referencia Cliente',
        help='Número de orden de compra o referencia del cliente'
    )

    x_vendedor_secundario_id = fields.Many2one(
        'res.users',
        string='Vendedor Secundario',
        tracking=True,
        domain="[('groups_id', 'in', [ref('sales_team.group_sale_salesman')])]"
    )

    x_comision_porcentaje = fields.Float(
        string='% Comisión Vendedor',
        digits=(5, 2),
        help='Porcentaje de comisión para el vendedor principal'
    )

    x_comision_secundario_porcentaje = fields.Float(
        string='% Comisión Vendedor Sec.',
        digits=(5, 2),
        help='Porcentaje de comisión para el vendedor secundario'
    )

    x_observaciones_internas = fields.Html(
        string='Observaciones Internas',
        help='Notas internas no incluidas en documentos impresos'
    )

    x_requiere_aprobacion = fields.Boolean(
        string='Requiere Aprobación',
        compute='_compute_requiere_aprobacion',
        store=True,
        help='Indica si la orden requiere aprobación por importe'
    )

    x_aprobado_por_id = fields.Many2one(
        'res.users',
        string='Aprobado Por',
        readonly=True,
        copy=False
    )

    x_fecha_aprobacion = fields.Datetime(
        string='Fecha Aprobación',
        readonly=True,
        copy=False
    )

    # Límite para requerir aprobación (ej. > 50,000)
    LIMITE_APROBACION = 50000.0

    @api.depends('amount_total', 'company_id')
    def _compute_requiere_aprobacion(self):
        for order in self:
            limite = order.company_id.x_limite_aprobacion_venta or self.LIMITE_APROBACION
            order.x_requiere_aprobacion = order.amount_total >= limite

    def action_aprobar(self):
        """Aprobar orden de venta"""
        self.ensure_one()
        if not self.env.user.has_group('sales_team.group_sale_manager'):
            raise UserError(_('Solo los gerentes de ventas pueden aprobar órdenes.'))
        self.write({
            'x_aprobado_por_id': self.env.user.id,
            'x_fecha_aprobacion': fields.Datetime.now(),
            'state': 'sale',
        })
        self.message_post(body=_('Orden aprobada por %s') % self.env.user.name)

    def action_confirm(self):
        """Sobrescribir confirmación para validar aprobación"""
        for order in self:
            if order.x_requiere_aprobacion and not order.x_aprobado_por_id:
                raise UserError(_(
                    'Esta orden requiere aprobación de un gerente de ventas '
                    '(importe ≥ %s).' % order.company_id.currency_id.format(order.company_id.x_limite_aprobacion_venta or self.LIMITE_APROBACION)
                ))
        return super().action_confirm()


class SaleOrderLine(models.Model):
    _inherit = 'sale.order.line'

    x_margen_estimado = fields.Float(
        string='Margen Estimado (%)',
        digits=(5, 2),
        compute='_compute_margen_estimado',
        store=True,
        help='Margen estimado basado en coste estándar'
    )

    x_descuento_maximo = fields.Float(
        string='Descuento Máximo (%)',
        digits=(5, 2),
        default=0.0,
        help='Descuento máximo permitido para esta línea'
    )

    @api.depends('price_unit', 'product_id', 'product_uom_qty')
    def _compute_margen_estimado(self):
        for line in self:
            if line.product_id and line.price_unit > 0:
                coste = line.product_id.standard_price
                if coste > 0:
                    line.x_margen_estimado = ((line.price_unit - coste) / line.price_unit) * 100
                else:
                    line.x_margen_estimado = 100.0
            else:
                line.x_margen_estimado = 0.0