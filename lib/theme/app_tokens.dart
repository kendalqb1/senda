// Senda — Design Tokens. Fuente única de verdad.
import 'package:flutter/widgets.dart';

/// Colores primitivos de marca.
abstract final class SendaColors {
  // Forest (primario)
  static const forest900 = Color(0xFF0E2A1E);
  static const forest700 = Color(0xFF173F2E);
  static const forest600 = Color(0xFF1F523B);
  static const forest500 = Color(0xFF2E6B4E);
  static const forest100 = Color(0xFFDCE9E1);
  static const forest50 = Color(0xFFEEF4F0);
  // Moss (secundario)
  static const moss700 = Color(0xFF5A6B4E);
  static const moss500 = Color(0xFF7C8C68);
  static const moss100 = Color(0xFFE7EADF);
  // Acentos
  static const crema600 = Color(0xFFC8814B);
  static const crema100 = Color(0xFFF6E7D6);
  static const cherry600 = Color(0xFFB5462F);
  // Neutros
  static const ink900 = Color(0xFF16170F);
  static const ink700 = Color(0xFF2E2F26);
  static const ink500 = Color(0xFF5C5E52);
  static const stone500 = Color(0xFF8A857C);
  static const stone300 = Color(0xFFC9C5BC);
  static const stone200 = Color(0xFFE4E1D9);
  static const stone100 = Color(0xFFF0EEE8);
  static const paper100 = Color(0xFFFBFAF6);
  static const paper0 = Color(0xFFFFFFFF);
  static const rating = Color(0xFFE0A93B);
}

/// Tokens semánticos resueltos por tema. Acceso vía `context.sp`.
@immutable
class SendaPalette {
  final Color bg, surface, surfaceAlt;
  final Color primary, onPrimary;
  final Color textPrimary, textSecondary, textMuted;
  final Color border, success, warning, danger, rating;
  const SendaPalette({
    required this.bg, required this.surface, required this.surfaceAlt,
    required this.primary, required this.onPrimary,
    required this.textPrimary, required this.textSecondary, required this.textMuted,
    required this.border, required this.success, required this.warning,
    required this.danger, required this.rating,
  });

  static const light = SendaPalette(
    bg: SendaColors.paper100, surface: SendaColors.paper0, surfaceAlt: SendaColors.forest50,
    primary: SendaColors.forest700, onPrimary: SendaColors.paper0,
    textPrimary: SendaColors.ink900, textSecondary: SendaColors.ink500, textMuted: SendaColors.stone500,
    border: SendaColors.stone200, success: SendaColors.forest500, warning: SendaColors.crema600,
    danger: SendaColors.cherry600, rating: SendaColors.rating,
  );

  static const dark = SendaPalette(
    bg: Color(0xFF10120D), surface: Color(0xFF1A1C15), surfaceAlt: Color(0xFF222419),
    primary: SendaColors.forest500, onPrimary: SendaColors.forest900,
    textPrimary: Color(0xFFF3F1E8), textSecondary: Color(0xFFB9B7AC), textMuted: Color(0xFF8A867B),
    border: Color(0xFF2E3026), success: Color(0xFF5FB587), warning: Color(0xFFE0A064),
    danger: Color(0xFFE06A50), rating: Color(0xFFF0C25F),
  );
}

/// Espaciado — base 4pt.
abstract final class Space {
  static const double s0 = 0, s1 = 4, s2 = 8, s3 = 12, s4 = 16,
      s5 = 20, s6 = 24, s8 = 32, s10 = 40, s12 = 48, s16 = 64;
  static const double gutter = s4;
}

/// Radios de esquina.
abstract final class Radii {
  static const Radius sm = Radius.circular(8);
  static const Radius md = Radius.circular(12);
  static const Radius lg = Radius.circular(16);
  static const Radius xl = Radius.circular(20);
  static const Radius xxl = Radius.circular(28);
  static const Radius full = Radius.circular(999);

  static const BorderRadius brSm = BorderRadius.all(sm);
  static const BorderRadius brMd = BorderRadius.all(md);
  static const BorderRadius brLg = BorderRadius.all(lg);
  static const BorderRadius brXl = BorderRadius.all(xl);
  static const BorderRadius brXxl = BorderRadius.all(xxl);
  static const BorderRadius brFull = BorderRadius.all(full);
}

/// Sombras de neblina suave.
abstract final class Shadows {
  static const List<BoxShadow> e1 = [
    BoxShadow(color: Color(0x0A16170F), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> e2 = [
    BoxShadow(color: Color(0x0F16170F), blurRadius: 16, offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> e3 = [
    BoxShadow(color: Color(0x1A16170F), blurRadius: 28, offset: Offset(0, 8)),
  ];
}

/// Tamaños fijos.
abstract final class Sizes {
  static const double touchMin = 48, iconSm = 16, icon = 20, iconNav = 24;
  static const double buttonLg = 56, buttonMd = 48, buttonSm = 40;
  static const double inputHeight = 52, tabBarHeight = 64;
}

/// Tokens de movimiento.
abstract final class Motion {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 360);
  static const Duration hero = Duration(milliseconds: 420);
  static const Duration ambient = Duration(milliseconds: 1400);
  static const Duration stagger = Duration(milliseconds: 60);

  static const Cubic standard = Cubic(0.22, 1, 0.36, 1);
  static const Cubic emphasized = Cubic(0.65, 0, 0.35, 1);
}
