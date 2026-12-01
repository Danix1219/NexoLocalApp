import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../../core/widgets/nexo_icon.dart';
import '../../core/widgets/ui.dart';
import '../../data/models.dart';

/// Un paso del historial contado a quien lo está leyendo.
class OrderStep {
  const OrderStep(this.title, this.icon, {this.negative = false});
  final String title;
  final String icon;
  final bool negative;
}

/// La API manda el tipo (`created`, `accepted`…) y quién actuó (`client` o
/// `provider`). [role] es el de quien mira y [other] el nombre de la otra parte.
OrderStep orderStep(TimelineEvent event, {required String role, required String other}) {
  final mine = event.actor == role;
  final name = other.trim().isEmpty ? 'La otra persona' : other.trim();
  return switch (event.type) {
    'created' => OrderStep(mine ? 'Hiciste el pedido' : '$name te hizo el pedido', 'send'),
    'accepted' => OrderStep(mine ? 'Aceptaste el pedido' : '$name aceptó el pedido', 'check'),
    'rejected' => OrderStep(mine ? 'Rechazaste el pedido' : '$name no pudo tomar el pedido', 'close', negative: true),
    'cancelled' => OrderStep(mine ? 'Cancelaste el servicio' : '$name canceló el servicio', 'close', negative: true),
    'resolved' => OrderStep(
      mine ? 'Marcaste el servicio como resuelto' : '$name marcó el servicio como resuelto',
      'check',
    ),
    'addressChanged' => OrderStep(mine ? 'Cambiaste el domicilio' : '$name cambió el domicilio', 'pin'),
    // Un tipo nuevo de la API nunca se muestra en inglés.
    _ => const OrderStep('El pedido se actualizó', 'info'),
  };
}

const _shortMonths = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

/// «Hoy, 9:46 p. m.», «Ayer, …» o «28 nov, …» (con año si no es el actual).
String orderStepTime(DateTime at, {DateTime? now}) {
  final d = at.toLocal();
  final today = (now ?? DateTime.now()).toLocal();
  final days = DateTime(today.year, today.month, today.day).difference(DateTime(d.year, d.month, d.day)).inDays;
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final time = '$hour:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'a. m.' : 'p. m.'}';
  final day = switch (days) {
    0 => 'Hoy',
    1 => 'Ayer',
    _ => '${d.day} ${_shortMonths[d.month - 1]}${d.year == today.year ? '' : ' ${d.year}'}',
  };
  return '$day, $time';
}

/// Línea de tiempo del pedido: del primer paso al más reciente.
class OrderHistory extends StatelessWidget {
  const OrderHistory({super.key, required this.events, required this.role, required this.other});
  final List<TimelineEvent> events;
  final String role;
  final String other;

  @override
  Widget build(BuildContext context) {
    return NexoCard(
      child: Column(
        children: [
          for (var i = 0; i < events.length; i++)
            _Row(
              step: orderStep(events[i], role: role, other: other),
              at: events[i].at,
              latest: i == events.length - 1,
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.step, required this.at, required this.latest});
  final OrderStep step;
  final DateTime? at;
  final bool latest;

  @override
  Widget build(BuildContext context) {
    final ink = step.negative ? NexoColors.danger : NexoColors.brand;
    final soft = step.negative ? NexoColors.warnSoft : NexoColors.brandSoft;
    // El paso más reciente va relleno; los anteriores, suaves.
    final dot = Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: latest ? ink : soft, shape: BoxShape.circle),
      child: NexoIcon(step.icon, size: 15, color: latest ? Colors.white : ink, strokeWidth: 2.2),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              dot,
              if (!latest)
                Expanded(
                  child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 3), color: NexoColors.line),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: latest ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.title, style: NexoText.body(14.5, weight: latest ? FontWeight.w800 : FontWeight.w600)),
                  if (at != null) ...[
                    const SizedBox(height: 2),
                    Text(orderStepTime(at!), style: NexoText.body(12.5, color: NexoColors.muted)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
