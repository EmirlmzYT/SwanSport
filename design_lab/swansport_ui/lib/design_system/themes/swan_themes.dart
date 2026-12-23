import 'package:flutter/material.dart';
import '../tokens/swan_color_tokens.dart';
import '../tokens/swan_layout_tokens.dart';
import '../typography/swan_text_theme.dart';

/// SwanSport Faz 2A açık ve koyu tema üreticisi.
class SwanThemes {
  const SwanThemes._();

  static ThemeData light() => _build(SwanSemanticColors.light, Brightness.light);
  static ThemeData dark() => _build(SwanSemanticColors.dark, Brightness.dark);

  static ThemeData _build(SwanSemanticColors colors, Brightness brightness) {
    final textTheme = SwanTextTheme.build(colors);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.brandPrimary,
      onPrimary: colors.onBrandPrimary,
      primaryContainer: colors.brandContainer,
      onPrimaryContainer: colors.selectedText,
      secondary: colors.accentMint,
      onSecondary: colors.brandNavy,
      secondaryContainer: colors.surfaceSubtle,
      onSecondaryContainer: colors.textPrimary,
      error: colors.error,
      onError: Colors.white,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.border,
      outlineVariant: colors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: SwanTextTheme.bodyFont,
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.surface,
      dividerColor: colors.border,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        titleTextStyle: textTheme.titleLarge,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: SwanRadiusTokens.card,
          side: BorderSide(color: colors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textMuted),
        labelStyle: textTheme.labelMedium?.copyWith(color: colors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: SwanRadiusTokens.control,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SwanRadiusTokens.control,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SwanRadiusTokens.control,
          borderSide: BorderSide(color: colors.brandPrimary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: SwanRadiusTokens.control,
          borderSide: BorderSide(color: colors.error),
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.border, thickness: 1, space: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: SwanRadiusTokens.sheet),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: SwanRadiusTokens.card),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.brandNavy,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: SwanRadiusTokens.control),
      ),
      focusColor: colors.brandPrimary.withValues(alpha: 0.14),
    );
  }
}
