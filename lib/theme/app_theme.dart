// Senda — ThemeData (light + dark) con SendaPalette como ThemeExtension.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

class SendaPaletteExt extends ThemeExtension<SendaPaletteExt> {
  final SendaPalette p;
  const SendaPaletteExt(this.p);

  @override
  SendaPaletteExt copyWith({SendaPalette? p}) => SendaPaletteExt(p ?? this.p);

  @override
  SendaPaletteExt lerp(ThemeExtension<SendaPaletteExt>? other, double t) => this;
}

extension SendaPaletteContext on BuildContext {
  SendaPalette get sp => Theme.of(this).extension<SendaPaletteExt>()!.p;
}

abstract final class AppTheme {
  static ThemeData get light => _build(SendaPalette.light, Brightness.light);
  static ThemeData get dark => _build(SendaPalette.dark, Brightness.dark);

  static ThemeData _build(SendaPalette p, Brightness b) {
    final scheme = ColorScheme(
      brightness: b,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: SendaColors.moss700,
      onSecondary: SendaColors.paper0,
      error: p.danger,
      onError: SendaColors.paper0,
      surface: p.surface,
      onSurface: p.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      extensions: [SendaPaletteExt(p)],
      textTheme: TextTheme(
        displayLarge: AppType.display.copyWith(color: p.textPrimary),
        headlineLarge: AppType.h1.copyWith(color: p.textPrimary),
        headlineMedium: AppType.h2.copyWith(color: p.textPrimary),
        titleLarge: AppType.title.copyWith(color: p.textPrimary),
        bodyLarge: AppType.bodyL.copyWith(color: p.textPrimary),
        bodyMedium: AppType.body.copyWith(color: p.textSecondary),
        labelLarge: AppType.label.copyWith(color: p.textPrimary),
        bodySmall: AppType.caption.copyWith(color: p.textMuted),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppType.title.copyWith(color: p.textPrimary),
        iconTheme: IconThemeData(color: p.textPrimary, size: Sizes.iconNav),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: Radii.brXl),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: Space.s4, vertical: Space.s3),
        hintStyle: AppType.body.copyWith(color: p.textMuted),
        border: OutlineInputBorder(
          borderRadius: Radii.brMd,
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Radii.brMd,
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: Radii.brMd,
          borderSide: BorderSide(color: SendaColors.forest500, width: 2),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        modalBackgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radii.xxl),
        ),
        showDragHandle: true,
        dragHandleColor: SendaColors.stone300,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SendaColors.ink900,
        contentTextStyle: AppType.body.copyWith(color: SendaColors.paper0),
        actionTextColor: SendaColors.crema600,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: Radii.brMd),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
    );
  }
}
