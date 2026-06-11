// Senda — Detalle del pedido: estado, timeline, productos, desglose, entrega y pago.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/format.dart';
import 'package:senda/data/models.dart';
import 'package:senda/domain/models/order.dart';
import 'package:senda/features/cart/cart_screen.dart';
import 'package:senda/features/orders/order_controller.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/order_progress.dart';
import 'package:senda/widgets/senda_button.dart';

const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'set', 'oct', 'nov', 'dic'
];
String _dateTime(DateTime d) {
  final l = d.toLocal();
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final ampm = l.hour < 12 ? 'am' : 'pm';
  return '${l.day} ${_months[l.month - 1]}, $h:${l.minute.toString().padLeft(2, '0')} $ampm';
}

class TrackingScreen extends ConsumerStatefulWidget {
  final String? orderId;
  final bool isPickup;
  const TrackingScreen({super.key, this.orderId, this.isPickup = false});
  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  // Progreso visual de demostración (no persiste; el estado real vive en la base).
  OrderStatus _status = OrderStatus.received;
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    if (widget.orderId == null) _advance();
  }

  List<OrderStatus> get _order => [
        OrderStatus.received,
        OrderStatus.preparing,
        OrderStatus.ready,
        if (!widget.isPickup) OrderStatus.onTheWay,
        OrderStatus.delivered,
      ];

  void _advance() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      final order = _order;
      final idx = order.indexOf(_status);
      if (idx + 1 < order.length) {
        setState(() => _status = order[idx + 1]);
        _advance();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final order = widget.orderId == null
        ? null
        : ref.watch(orderByIdProvider(widget.orderId!)).asData?.value;

    if (order != null && !_seeded) {
      _seeded = true;
      _status = order.status;
      if (order.status != OrderStatus.delivered) _advance();
    }
    final delivered = _status == OrderStatus.delivered;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.orderId == null
            ? 'Pedido'
            : 'Pedido #${widget.orderId!.substring(0, 6).toUpperCase()}'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              Space.s5, Space.s4, Space.s5, Space.s8),
          children: [
            // Encabezado de estado.
            Text(
                delivered
                    ? (widget.isPickup
                        ? '¡Pura vida! Recogido'
                        : '¡Pura vida! Entregado')
                    : (widget.isPickup ? 'Listo ~ 1:20 pm' : 'Llega ~ 1:30 pm'),
                style: AppType.h1.copyWith(color: p.textPrimary)),
            const SizedBox(height: 4),
            Text(
                delivered
                    ? 'Gracias por pedir con Senda'
                    : widget.isPickup
                        ? 'Te avisamos cuando esté listo'
                        : 'Tu pedido va en camino',
                style: AppType.body.copyWith(color: p.textSecondary)),
            const SizedBox(height: Space.s6),

            // Timeline.
            _Card(
              child: OrderProgress(
                current: _status,
                isPickup: widget.isPickup,
                times: const {
                  OrderStatus.received: '1:02 pm',
                  OrderStatus.preparing: '1:05 pm',
                },
              ),
            ),

            if (order != null) ...[
              const SizedBox(height: Space.s4),
              // Productos + desglose.
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(order.restaurantName,
                              style: AppType.title
                                  .copyWith(color: p.textPrimary, fontSize: 17)),
                        ),
                        Text(_dateTime(order.createdAt),
                            style: AppType.caption
                                .copyWith(color: p.textMuted)),
                      ],
                    ),
                    const SizedBox(height: Space.s3),
                    for (final item in order.items) ...[
                      _ItemRow(item: item),
                      const SizedBox(height: Space.s3),
                    ],
                    Divider(height: 1, color: p.border),
                    const SizedBox(height: Space.s3),
                    _SummaryLine(
                        label: 'Subtotal', value: money(order.subtotal)),
                    const SizedBox(height: Space.s2),
                    _SummaryLine(
                        label: order.isPickup ? 'Recoger en tienda' : 'Envío',
                        value: order.deliveryFee == 0
                            ? 'Gratis'
                            : money(order.deliveryFee)),
                    const SizedBox(height: Space.s3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total',
                            style: AppType.title.copyWith(color: p.textPrimary)),
                        Text(money(order.total),
                            style: AppType.price(AppType.title)
                                .copyWith(color: p.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.s4),
              // Entrega.
              _InfoCard(
                icon: order.isPickup
                    ? Icons.storefront_rounded
                    : Icons.location_on_outlined,
                title: order.isPickup ? 'Recoger en tienda' : 'Entrega',
                lines: [
                  if (!order.isPickup &&
                      (order.addressReference?.isNotEmpty ?? false))
                    order.addressReference!
                  else if (order.isPickup)
                    'Pasás a retirarlo al local'
                  else
                    'Sin dirección',
                ],
              ),
              const SizedBox(height: Space.s3),
              // Pago.
              _InfoCard(
                icon: order.payment.icon,
                title: 'Pago',
                lines: [order.payment.label, order.payment.hint],
              ),
            ],

            const SizedBox(height: Space.s6),
            if (order != null)
              SendaButton(
                'Repetir pedido',
                icon: Icons.replay_rounded,
                onPressed: () {
                  repeatOrderIntoCart(ref, order);
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const CartScreen()));
                },
              ),
            const SizedBox(height: Space.s3),
            SendaButton(
              'Contactar por WhatsApp',
              variant: SendaButtonVariant.outline,
              icon: Icons.chat_bubble_outline_rounded,
              onPressed: () {},
            ),
            const SizedBox(height: Space.s3),
            SendaButton('Volver al inicio',
                variant: SendaButtonVariant.ghost,
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst)),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta base del detalle.
class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.s4),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: Radii.brLg,
        border: Border.all(color: p.border),
        boxShadow: Shadows.e1,
      ),
      child: child,
    );
  }
}

class _ItemRow extends StatelessWidget {
  final AppOrderItem item;
  const _ItemRow({required this.item});
  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final extras = [
      ...item.options,
      if (item.notes != null && item.notes!.isNotEmpty) '“${item.notes}”',
    ].join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Badge de cantidad.
        Container(
          margin: const EdgeInsets.only(top: 1),
          padding: const EdgeInsets.symmetric(horizontal: Space.s2, vertical: 2),
          decoration: BoxDecoration(
              color: p.surfaceAlt, borderRadius: Radii.brSm),
          child: Text('${item.qty}×',
              style: AppType.price(AppType.caption)
                  .copyWith(color: p.textSecondary)),
        ),
        const SizedBox(width: Space.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.productName,
                  style: AppType.bodyL
                      .copyWith(color: p.textPrimary, fontSize: 15)),
              if (extras.isNotEmpty)
                Text(extras,
                    style: AppType.caption.copyWith(color: p.textMuted)),
            ],
          ),
        ),
        const SizedBox(width: Space.s2),
        Text(money(item.lineTotal),
            style: AppType.price(AppType.body).copyWith(color: p.textPrimary)),
      ],
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label, value;
  const _SummaryLine({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppType.body.copyWith(color: p.textSecondary)),
        Text(value,
            style: AppType.price(AppType.body).copyWith(color: p.textPrimary)),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> lines;
  const _InfoCard(
      {required this.icon, required this.title, required this.lines});
  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return _Card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration:
                BoxDecoration(color: p.surfaceAlt, borderRadius: Radii.brMd),
            child: Icon(icon, size: 20, color: p.primary),
          ),
          const SizedBox(width: Space.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppType.overline.copyWith(color: p.textMuted)),
                const SizedBox(height: 2),
                for (final l in lines)
                  Text(l,
                      style: AppType.body.copyWith(color: p.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
