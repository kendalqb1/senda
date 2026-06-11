// Senda — Botón del sistema. Variantes + estados + feedback háptico.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/theme/app_theme.dart';

enum SendaButtonVariant { primary, secondary, outline, ghost, danger }

enum SendaButtonSize { lg, md, sm }

class SendaButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final SendaButtonVariant variant;
  final SendaButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expand;

  const SendaButton(
    this.label, {
    super.key,
    this.onPressed,
    this.variant = SendaButtonVariant.primary,
    this.size = SendaButtonSize.lg,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  @override
  State<SendaButton> createState() => _SendaButtonState();
}

class _SendaButtonState extends State<SendaButton> {
  bool _pressed = false;

  double get _height => switch (widget.size) {
        SendaButtonSize.lg => Sizes.buttonLg,
        SendaButtonSize.md => Sizes.buttonMd,
        SendaButtonSize.sm => Sizes.buttonSm,
      };

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final enabled = widget.onPressed != null && !widget.loading;

    final (Color bg, Color fg, BoxBorder? border, List<BoxShadow> shadow) =
        switch (widget.variant) {
      SendaButtonVariant.primary => (p.primary, p.onPrimary, null, Shadows.e2),
      SendaButtonVariant.secondary => (p.surfaceAlt, p.textPrimary, null, Shadows.e1),
      SendaButtonVariant.outline => (
          Colors.transparent,
          p.textPrimary,
          Border.all(color: p.border),
          const <BoxShadow>[]
        ),
      SendaButtonVariant.ghost => (Colors.transparent, p.primary, null, const <BoxShadow>[]),
      SendaButtonVariant.danger => (Colors.transparent, p.danger, null, const <BoxShadow>[]),
    };

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: enabled
            ? (_) {
                setState(() => _pressed = false);
                if (widget.variant == SendaButtonVariant.primary) {
                  HapticFeedback.lightImpact();
                }
                widget.onPressed!();
              }
            : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: Motion.instant,
          curve: Motion.standard,
          child: AnimatedContainer(
            duration: Motion.fast,
            height: _height,
            width: widget.expand ? double.infinity : null,
            padding: EdgeInsets.symmetric(
                horizontal: widget.expand ? Space.s4 : Space.s6),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: Radii.brFull,
              border: border,
              boxShadow: _pressed ? Shadows.e1 : shadow,
            ),
            alignment: Alignment.center,
            child: widget.loading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: Sizes.icon, color: fg),
                        const SizedBox(width: Space.s2),
                      ],
                      Text(widget.label,
                          style: AppType.label.copyWith(color: fg, fontSize: 15)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
