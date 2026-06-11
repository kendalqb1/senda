// Senda — Presets de movimiento sobre flutter_animate.
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'app_tokens.dart';

abstract final class AppMotion {
  /// Entrada estándar: fade + slide up sutil.
  static Widget fadeInUp(Widget child, {Duration? delay}) => child
      .animate(delay: delay)
      .fadeIn(duration: Motion.base, curve: Motion.standard)
      .slideY(begin: 0.08, end: 0, duration: Motion.base, curve: Motion.standard);

  /// Lista con stagger (máx ~6 visibles).
  static List<Widget> staggerList(List<Widget> children) {
    return List.generate(children.length, (i) {
      final delay = Motion.stagger * (i < 6 ? i : 6);
      return fadeInUp(children[i], delay: delay);
    });
  }

  /// Pop de confirmación.
  static Widget pop(Widget child) => child
      .animate()
      .scaleXY(begin: 0.8, end: 1, duration: Motion.fast, curve: Curves.easeOutBack);

  /// Número con rolling (precio/total recalculado en vivo).
  static Widget rollingPrice(String value, TextStyle style) => AnimatedSwitcher(
        duration: Motion.fast,
        switchInCurve: Motion.standard,
        transitionBuilder: (c, anim) => SlideTransition(
          position:
              Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(anim),
          child: FadeTransition(opacity: anim, child: c),
        ),
        child: Text(value, key: ValueKey(value), style: style),
      );
}

bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;
