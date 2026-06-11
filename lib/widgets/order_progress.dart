// Senda — Timeline de estado de pedido con nodo activo pulsante.
import 'package:flutter/material.dart';
import 'package:senda/data/models.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/theme/app_theme.dart';

class _Step {
  final OrderStatus status;
  final String label;
  final String? time;
  const _Step(this.status, this.label, {this.time});
}

class OrderProgress extends StatelessWidget {
  final OrderStatus current;
  final bool isPickup;
  final Map<OrderStatus, String> times;

  const OrderProgress({
    super.key,
    required this.current,
    this.isPickup = false,
    this.times = const {},
  });

  List<_Step> get _steps => [
        _Step(OrderStatus.received, 'Pedido recibido',
            time: times[OrderStatus.received]),
        _Step(OrderStatus.preparing, 'En preparación',
            time: times[OrderStatus.preparing]),
        _Step(OrderStatus.ready, isPickup ? 'Listo para recoger' : 'Listo',
            time: times[OrderStatus.ready]),
        if (!isPickup)
          _Step(OrderStatus.onTheWay, 'En camino',
              time: times[OrderStatus.onTheWay]),
        _Step(OrderStatus.delivered, isPickup ? 'Recogido' : 'Entregado',
            time: times[OrderStatus.delivered]),
      ];

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final steps = _steps;
    final currentIndex = steps.indexWhere((s) => s.status == current);

    return Column(
      children: List.generate(steps.length, (i) {
        final isDone = i < currentIndex;
        final isActive = i == currentIndex;
        final isLast = i == steps.length - 1;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  _Node(
                      isDone: isDone,
                      isActive: isActive,
                      color: p.primary,
                      idle: SendaColors.stone300),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: isDone ? p.primary : p.border,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: Space.s4),
              Padding(
                padding: const EdgeInsets.only(bottom: Space.s6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      steps[i].label,
                      style: AppType.title.copyWith(
                        color: (isDone || isActive)
                            ? p.textPrimary
                            : p.textMuted,
                        fontSize: 17,
                      ),
                    ),
                    if (steps[i].time != null)
                      Text(steps[i].time!,
                          style: AppType.caption
                              .copyWith(color: p.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _Node extends StatefulWidget {
  final bool isDone, isActive;
  final Color color, idle;
  const _Node(
      {required this.isDone,
      required this.isActive,
      required this.color,
      required this.idle});

  @override
  State<_Node> createState() => _NodeState();
}

class _NodeState extends State<_Node> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: Motion.ambient)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 24.0;
    final filled = widget.isDone || widget.isActive;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.isActive)
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) => Container(
                width: size + (_c.value * 16),
                height: size + (_c.value * 16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: (1 - _c.value) * 0.25),
                ),
              ),
            ),
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? widget.color : Colors.transparent,
              border: filled ? null : Border.all(color: widget.idle, width: 2),
            ),
            child: widget.isDone
                ? const Icon(Icons.check_rounded,
                    size: 15, color: SendaColors.paper0)
                : null,
          ),
        ],
      ),
    );
  }
}
