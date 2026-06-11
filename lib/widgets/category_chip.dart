// Senda — Chip de categoría (fila horizontal del Home).
import 'package:flutter/material.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/theme/app_theme.dart';

class CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            AnimatedContainer(
              duration: Motion.fast,
              curve: Motion.standard,
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: active ? p.primary : SendaColors.forest50,
                borderRadius: Radii.brFull,
                boxShadow: active ? Shadows.e2 : null,
              ),
              child: Icon(icon,
                  size: 24, color: active ? p.onPrimary : SendaColors.forest700),
            ),
            const SizedBox(height: Space.s2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.caption.copyWith(
                color: active ? p.textPrimary : p.textSecondary,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
