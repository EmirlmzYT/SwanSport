import 'package:flutter/material.dart';

/// SwanSport Faz 2A semantik renk belirteçleri (Light & Dark).
class SwanSemanticColors extends ThemeExtension<SwanSemanticColors> {
  const SwanSemanticColors({
    required this.brandPrimary,
    required this.brandPrimaryHover,
    required this.brandPrimaryDark,
    required this.brandContainer,
    required this.onBrandPrimary,
    required this.brandNavy,
    required this.accentMint,
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceElevated,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.disabledBg,
    required this.disabledText,
    required this.selectedBg,
    required this.selectedBorder,
    required this.selectedText,
    required this.success,
    required this.successBg,
    required this.successText,
    required this.warning,
    required this.warningBg,
    required this.warningText,
    required this.error,
    required this.errorBg,
    required this.errorText,
    required this.info,
    required this.infoBg,
    required this.infoText,
    required this.chartPalette,
  });

  final Color brandPrimary;
  final Color brandPrimaryHover;
  final Color brandPrimaryDark;
  final Color brandContainer;
  final Color onBrandPrimary;
  final Color brandNavy;
  final Color accentMint;

  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceElevated;
  final Color border;
  final Color borderStrong;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color disabledBg;
  final Color disabledText;
  final Color selectedBg;
  final Color selectedBorder;
  final Color selectedText;

  final Color success;
  final Color successBg;
  final Color successText;
  final Color warning;
  final Color warningBg;
  final Color warningText;
  final Color error;
  final Color errorBg;
  final Color errorText;
  final Color info;
  final Color infoBg;
  final Color infoText;
  final List<Color> chartPalette;

  /// Orijinal SwanProductColors (4b61bf31bbf6387d422d1c17575b1dbc9c084ee9) ile birebir hizalanmış açık tema.
  static const light = SwanSemanticColors(
    brandPrimary: Color(0xFF00767E), // SwanProductColors.accentFill
    brandPrimaryHover: Color(0xFF005E64), // SwanColors.primaryPressed
    brandPrimaryDark: Color(0xFF008C95), // SwanProductColors.accent
    brandContainer: Color(0xFFD7F4F3), // SwanColors.primaryContainer
    onBrandPrimary: Color(0xFFFFFFFF),
    brandNavy: Color(0xFF111827), // SwanProductColors.lightInk
    accentMint: Color(0xFF2FBFB6), // SwanProductColors.darkAccent
    background: Color(0xFFF4F7FA), // SwanProductColors.lightBackground
    surface: Color(0xFFFFFFFF), // SwanProductColors.lightSurface
    surfaceSubtle: Color(0xFFF1F5F8), // SwanProductColors.lightSurfaceAlt
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFEAEEF3), // SwanProductColors.lightLine
    borderStrong: Color(0xFFD6D9DD), // SwanColors.outline
    textPrimary: Color(0xFF111827), // SwanProductColors.lightInk
    textSecondary: Color(0xFF636B77), // SwanProductColors.lightInkMuted
    textMuted: Color(0xFF6B7280), // SwanColors.textSecondary
    disabledBg: Color(0xFFE4E7EC),
    disabledText: Color(0xFF98A2B3),
    selectedBg: Color(0x1A008C95), // SwanProductColors.accentSoft
    selectedBorder: Color(0xFF008C95),
    selectedText: Color(0xFF005E64),
    success: Color(0xFF047857), // SwanProductColors.successFill
    successBg: Color(0xFFE6F4EE),
    successText: Color(0xFF047857),
    warning: Color(0xFFD9860B), // SwanProductColors.warning
    warningBg: Color(0xFFFEF3E2),
    warningText: Color(0xFF925506),
    error: Color(0xFFC93636),
    errorBg: Color(0xFFFCEAEA),
    errorText: Color(0xFF9F1239),
    info: Color(0xFF2563EB), // SwanColors.info
    infoBg: Color(0xFFE9F1FC),
    infoText: Color(0xFF1E40AF),
    chartPalette: [
      Color(0xFF008C95),
      Color(0xFF00767E),
      Color(0xFF111827),
      Color(0xFF2563EB),
      Color(0xFFD9860B),
    ],
  );

  /// Orijinal SwanProductColors (4b61bf31bbf6387d422d1c17575b1dbc9c084ee9) ile birebir hizalanmış koyu tema.
  static const dark = SwanSemanticColors(
    brandPrimary: Color(0xFF2FBFB6), // SwanProductColors.darkAccent
    brandPrimaryHover: Color(0xFF45D1CC),
    brandPrimaryDark: Color(0xFF008C95),
    brandContainer: Color(0xFF123736),
    onBrandPrimary: Color(0xFF0A111E),
    brandNavy: Color(0xFF101722), // ConsoleTheme.commandBackground
    accentMint: Color(0xFF2FBFB6),
    background: Color(0xFF0A111E), // SwanProductColors.darkBackground
    surface: Color(0xFF1B273A), // SwanProductColors.darkSurface
    surfaceSubtle: Color(0xFF1A2537), // SwanProductColors.darkSurfaceAlt
    surfaceElevated: Color(0xFF202B3A), // ConsoleTheme.commandSurfaceAlt
    border: Color(0xFF233149), // SwanProductColors.darkLine
    borderStrong: Color(0xFF2C3848), // ConsoleTheme.commandOutline
    textPrimary: Color(0xFFFFFFFF), // SwanProductColors.darkInk
    textSecondary: Color(0xFF8A97AC), // SwanProductColors.darkInkMuted
    textMuted: Color(0xFF94A3B8), // ConsoleTheme.commandMuted
    disabledBg: Color(0xFF1A2537),
    disabledText: Color(0xFF607089),
    selectedBg: Color(0x1A2FBFB6), // SwanProductColors.darkAccentSoft
    selectedBorder: Color(0xFF2FBFB6),
    selectedText: Color(0xFFD7F4F3),
    success: Color(0xFF10B981), // SwanProductColors.success
    successBg: Color(0xFF103227),
    successText: Color(0xFFA7F3D0),
    warning: Color(0xFFF59E0B), // ConsoleTheme.commandSecondary
    warningBg: Color(0xFF3A280A),
    warningText: Color(0xFFFDE68A),
    error: Color(0xFFF43F5E), // SwanProductColors.danger
    errorBg: Color(0xFF3B1518),
    errorText: Color(0xFFFECDD3),
    info: Color(0xFF60A5FA),
    infoBg: Color(0xFF122845),
    infoText: Color(0xFFBFDBFE),
    chartPalette: [
      Color(0xFF2FBFB6),
      Color(0xFF00C7B1),
      Color(0xFF60A5FA),
      Color(0xFFF59E0B),
      Color(0xFF94A3B8),
    ],
  );

  @override
  SwanSemanticColors copyWith({
    Color? brandPrimary,
    Color? brandPrimaryHover,
    Color? brandPrimaryDark,
    Color? brandContainer,
    Color? onBrandPrimary,
    Color? brandNavy,
    Color? accentMint,
    Color? background,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceElevated,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? disabledBg,
    Color? disabledText,
    Color? selectedBg,
    Color? selectedBorder,
    Color? selectedText,
    Color? success,
    Color? successBg,
    Color? successText,
    Color? warning,
    Color? warningBg,
    Color? warningText,
    Color? error,
    Color? errorBg,
    Color? errorText,
    Color? info,
    Color? infoBg,
    Color? infoText,
    List<Color>? chartPalette,
  }) {
    return SwanSemanticColors(
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandPrimaryHover: brandPrimaryHover ?? this.brandPrimaryHover,
      brandPrimaryDark: brandPrimaryDark ?? this.brandPrimaryDark,
      brandContainer: brandContainer ?? this.brandContainer,
      onBrandPrimary: onBrandPrimary ?? this.onBrandPrimary,
      brandNavy: brandNavy ?? this.brandNavy,
      accentMint: accentMint ?? this.accentMint,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      disabledBg: disabledBg ?? this.disabledBg,
      disabledText: disabledText ?? this.disabledText,
      selectedBg: selectedBg ?? this.selectedBg,
      selectedBorder: selectedBorder ?? this.selectedBorder,
      selectedText: selectedText ?? this.selectedText,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      successText: successText ?? this.successText,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      warningText: warningText ?? this.warningText,
      error: error ?? this.error,
      errorBg: errorBg ?? this.errorBg,
      errorText: errorText ?? this.errorText,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
      infoText: infoText ?? this.infoText,
      chartPalette: chartPalette ?? this.chartPalette,
    );
  }

  @override
  SwanSemanticColors lerp(ThemeExtension<SwanSemanticColors>? other, double t) {
    if (other is! SwanSemanticColors) return this;
    return SwanSemanticColors(
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandPrimaryHover: Color.lerp(brandPrimaryHover, other.brandPrimaryHover, t)!,
      brandPrimaryDark: Color.lerp(brandPrimaryDark, other.brandPrimaryDark, t)!,
      brandContainer: Color.lerp(brandContainer, other.brandContainer, t)!,
      onBrandPrimary: Color.lerp(onBrandPrimary, other.onBrandPrimary, t)!,
      brandNavy: Color.lerp(brandNavy, other.brandNavy, t)!,
      accentMint: Color.lerp(accentMint, other.accentMint, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      disabledBg: Color.lerp(disabledBg, other.disabledBg, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      selectedBg: Color.lerp(selectedBg, other.selectedBg, t)!,
      selectedBorder: Color.lerp(selectedBorder, other.selectedBorder, t)!,
      selectedText: Color.lerp(selectedText, other.selectedText, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
      errorText: Color.lerp(errorText, other.errorText, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoText: Color.lerp(infoText, other.infoText, t)!,
      chartPalette: other.chartPalette,
    );
  }
}

extension SwanColorsContext on BuildContext {
  SwanSemanticColors get swanColors =>
      Theme.of(this).extension<SwanSemanticColors>() ?? SwanSemanticColors.light;
}
