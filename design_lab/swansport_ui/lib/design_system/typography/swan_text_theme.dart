import 'package:flutter/material.dart';
import '../tokens/swan_color_tokens.dart';

/// Türkçe karakter desteği yüksek Sora (başlık) + PlusJakartaSans (gövde) tipografisi.
class SwanTextTheme {
  const SwanTextTheme._();

  static const String displayFont = 'Sora';
  static const String bodyFont = 'PlusJakartaSans';

  static TextTheme build(SwanSemanticColors colors) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: displayFont,
        fontSize: 28,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: colors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFont,
        fontSize: 22,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: colors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: displayFont,
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: colors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 15,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 13,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 15,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: colors.textMuted,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: colors.textSecondary,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: colors.textMuted,
      ),
    );
  }

  /// Finansal sayılar için tabular figures stili.
  static TextStyle numeric(
    BuildContext context, {
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color? color,
  }) {
    final c = context.swanColors;
    return TextStyle(
      fontFamily: displayFont,
      fontSize: size,
      height: 1.15,
      fontWeight: weight,
      letterSpacing: -0.4,
      color: color ?? c.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
