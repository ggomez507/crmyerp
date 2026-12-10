# -*- coding: utf-8 -*-
# Part of Mi Empresa. See LICENSE file for full copyright and licensing details.

from odoo import models, fields, api


class CrmLead(models.Model):
    _inherit = 'crm.lead'

    # Campos extra para oportunidades
    x_origen_lead = fields.Selection([
        ('web', 'Web'),
        ('referido', 'Referido'),
        ('feria', 'Feria/Evento'),
        ('llamada_fria', 'Llamada en Frío'),
        ('email_marketing', 'Email Marketing'),
        ('redes_sociales', 'Redes Sociales'),
        ('otro', 'Otro'),
    ], string='Origen del Lead', default='web', tracking=True)

    x_campana_id = fields.Many2one(
        'utm.campaign',
        string='Campaña Origen',
        help='Campaña de marketing que generó este lead'
    )

    x_presupuesto_estimado = fields.Monetary(
        string='Presupuesto Estimado',
        currency_field='company_currency_id',
        help='Presupuesto que el cliente tiene estimado'
    )

    x_fecha_cierre_estimada = fields.Date(
        string='Fecha Cierre Estimada',
        help='Fecha estimada para cerrar la oportunidad'
    )

    x_probabilidad_manual = fields.Integer(
        string='Probabilidad Manual (%)',
        help='Probabilidad asignada manualmente por el vendedor',
        group_operator='avg'
    )

    x_comentarios_internos = fields.Html(
        string='Comentarios Internos',
        help='Notas internas del equipo de ventas (no visibles para cliente)'
    )

    x_competidor = fields.Char(
        string='Competidor Principal',
        help='Nombre del competidor principal en esta oportunidad'
    )

    x_motivo_perdida_detallado = fields.Text(
        string='Motivo Detallado de Pérdida',
        help='Explicación detallada cuando se pierde la oportunidad'
    )

    # Método para acción personalizada
    def action_enviar_cotizacion(self):
        self.ensure_one()
        return {
            'type': 'ir.actions.act_window',
            'name': 'Crear Cotización',
            'res_model': 'sale.order',
            'view_mode': 'form',
            'context': {
                'default_partner_id': self.partner_id.id,
                'default_opportunity_id': self.id,
                'default_user_id': self.user_id.id,
            },
            'target': 'current',
        }

    @api.onchange('x_probabilidad_manual')
    def _onchange_probabilidad_manual(self):
        if self.x_probabilidad_manual:
            self.probability = self.x_probabilidad_manual