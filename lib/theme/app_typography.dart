// Senda — Escala tipográfica (Plus Jakarta Sans vía google_fonts).
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_tokens.dart';

abstract final class AppType {
  static const List<FontFeature> _tnum = [FontFeature.tabularFigures()];

  static TextStyle _s(double size, double line, FontWeight w, double tracking,
          {Color? color}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        height: line / size,
        fontWeight: w,
        letterSpacing: tracking,
        color: color ?? SendaColors.ink900,
      );

  static TextStyle get display => _s(40, 46, FontWeight.w800, -0.5);
  static TextStyle get h1 => _s(32, 38, FontWeight.w700, -0.4);
  static TextStyle get h2 => _s(26, 32, FontWeight.w700, -0.3);
  static TextStyle get title => _s(20, 26, FontWeight.w600, -0.2);
  static TextStyle get bodyL => _s(17, 26, FontWeight.w400, 0);
  static TextStyle get body => _s(15, 22, FontWeight.w400, 0);
  static TextStyle get label => _s(14, 18, FontWeight.w600, 0);
  static TextStyle get caption => _s(13, 16, FontWeight.w500, 0.1);
  static TextStyle get overline => _s(11, 14, FontWeight.w700, 0.8);

  /// Para precios/tiempos: cifras tabulares + peso bold.
  static TextStyle price(TextStyle base) =>
      base.copyWith(fontFeatures: _tnum, fontWeight: FontWeight.w700);
}
