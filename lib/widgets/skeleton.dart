// Senda — Skeleton loading con shimmer (sin dependencias externas).
import 'package:flutter/material.dart';
import 'package:senda/theme/app_tokens.dart';

class Skeleton extends StatefulWidget {
  final double width, height;
  final BorderRadius radius;
  const Skeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = Radii.brSm,
  });

  /// Bloque que imita una RestaurantCard mientras carga.
  static Widget card() => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(height: 160, radius: Radii.brXl),
          SizedBox(height: Space.s3),
          Skeleton(width: 180, height: 18, radius: Radii.brSm),
          SizedBox(height: Space.s2),
          Skeleton(width: 120, height: 13, radius: Radii.brSm),
        ],
      );

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: Motion.ambient)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final dx = (_c.value * 2 - 1);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.radius,
            gradient: LinearGradient(
              begin: Alignment(-1 + dx, 0),
              end: Alignment(1 + dx, 0),
              colors: const [
                SendaColors.stone200,
                SendaColors.stone100,
                SendaColors.stone200,
              ],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}
