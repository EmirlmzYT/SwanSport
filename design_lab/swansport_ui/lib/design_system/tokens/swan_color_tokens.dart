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

  static const light = SwanSemanticColors(
    brandPrimary: Color(0xFF007F83),
    brandPrimaryHover: Color(0xFF006B6E),
    brandPrimaryDark: Color(0xFF005F63),
    brandContainer: Color(0xFFE0F5F4),
    onBrandPrimary: Color(0xFFFFFFFF),
    brandNavy: Color(0xFF0B1526),
    accentMint: Color(0xFF20C9AE),
    background: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEEF2F6),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFDDE3EA),
    borderStrong: Color(0xFFB8C2CE),
    textPrimary: Color(0xFF101828),
    textSecondary: Color(0xFF475467),
    textMuted: Color(0xFF667085),
    disabledBg: Color(0xFFEAECF0),
    disabledText: Color(0xFF98A2B3),
    selectedBg: Color(0xFFE0F5F4),
    selectedBorder: Color(0xFF007F83),
    selectedText: Color(0xFF004F52),
    success: Color(0xFF16855B),
    successBg: Color(0xFFE6F4EE),
    successText: Color(0xFF0D5B3E),
    warning: Color(0xFFB45309),
    warningBg: Color(0xFFFEF3E2),
    warningText: Color(0xFF7A3504),
    error: Color(0xFFC93636),
    errorBg: Color(0xFFFCEAEA),
    errorText: Color(0xFF8C1D1D),
    info: Color(0xFF1D5EC4),
    infoBg: Color(0xFFE9F1FC),
    infoText: Color(0xFF143E85),
    chartPalette: [
      Color(0xFF007F83),
      Color(0xFF20C9AE),
      Color(0xFF0B1526),
      Color(0xFF1D5EC4),
      Color(0xFFB45309),
    ],
  );

  static const dark = SwanSemanticColors(
    brandPrimary: Color(0xFF28C2BD),
    brandPrimaryHover: Color(0xFF45D1CC),
    brandPrimaryDark: Color(0xFF149E99),
    brandContainer: Color(0xFF0E3336),
    onBrandPrimary: Color(0xFF061618),
    brandNavy: Color(0xFF0B1526),
    accentMint: Color(0xFF20C9AE),
    background: Color(0xFF0A101B),
    surface: Color(0xFF111A29),
    surfaceSubtle: Color(0xFF182336),
    surfaceElevated: Color(0xFF1D2A40),
    border: Color(0xFF26354D),
    borderStrong: Color(0xFF3A4E6E),
    textPrimary: Color(0xFFF2F5F9),
    textSecondary: Color(0xFFB8C4D4),
    textMuted: Color(0xFF8D9CB2),
    disabledBg: Color(0xFF1B2433),
    disabledText: Color(0xFF607089),
    selectedBg: Color(0xFF0F3B3E),
    selectedBorder: Color(0xFF28C2BD),
    selectedText: Color(0xFFD6F7F5),
    success: Color(0xFF34C48B),
    successBg: Color(0xFF103227),
    successText: Color(0xFFA7F0CE),
    warning: Color(0xFFF5A524),
    warningBg: Color(0xFF3A280A),
    warningText: Color(0xFFFDE0A6),
    error: Color(0xFFF06A6A),
    errorBg: Color(0xFF3B1518),
    errorText: Color(0xFFFCC5C5),
    info: Color(0xFF60A5FA),
    infoBg: Color(0xFF122845),
    infoText: Color(0xFFC5DEFD),
    chartPalette: [
      Color(0xFF28C2BD),
      Color(0xFF20C9AE),
      Color(0xFF60A5FA),
      Color(0xFFF5A524),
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
