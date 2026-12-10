# -*- coding: utf-8 -*-
# Part of Mi Empresa. See LICENSE file for full copyright and licensing details.

from odoo import models, fields


class CrmStage(models.Model):
    _inherit = 'crm.stage'

    # Campos extra para etapas
    x_requiere_cotizacion = fields.Boolean(
        string='Requiere Cotización',
        default=False,
        help='Indica si en esta etapa se debe enviar una cotización formal'
    )

    x_dias_maximos = fields.Integer(
        string='Días Máximos en Etapa',
        default=0,
        help='Días máximos que una oportunidad puede estar en esta etapa (0 = sin límite)'
    )

    x_accion_automatica = fields.Selection([
        ('ninguna', 'Ninguna'),
        ('enviar_email', 'Enviar Email Automático'),
        ('crear_actividad', 'Crear Actividad de Seguimiento'),
        ('notificar_gerente', 'Notificar a Gerente de Ventas'),
    ], string='Acción Automática', default='ninguna')

    x_template_id = fields.Many2one(
        'mail.template',
        string='Plantilla de Email',
        domain="[('model', '=', 'crm.lead')]",
        help='Plantilla a usar si la acción es enviar email'
    )

    x_actividad_tipo_id = fields.Many2one(
        'mail.activity.type',
        string='Tipo de Actividad',
        help='Tipo de actividad a crear si la acción es crear actividad'
    )

    x_actividad_usuario_id = fields.Many2one(
        'res.users',
        string='Usuario para Actividad',
        help='Usuario asignado a la actividad automática'
    )