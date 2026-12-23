import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Onaylı SwanSport tasarım belirteçleri (SS-P2-003).
/// Kaynak: 4b61bf31bbf6387d422d1c17575b1dbc9c084ee9 (SwanProductColors / SwanProductRadius).
class ApprovedTokens {
  const ApprovedTokens._();

  // Marka renkleri
  static const Color primary = Color(0xFF008C95);
  static const Color primaryAction = Color(0xFF00767E);
  static const Color softTeal = Color(0xFFD7F4F3);

  // Açık tema
  static const Color lightBg = Color(0xFFF4F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF1F5F8);
  static const Color lightBorder = Color(0xFFEAEEF3);
  static const Color lightBorderStrong = Color(0xFFD6D9DD);
  static const Color lightText = Color(0xFF111827);
  static const Color lightTextMuted = Color(0xFF636B77);

  // Koyu tema
  static const Color darkBg = Color(0xFF0A111E);
  static const Color darkSurface = Color(0xFF1B273A);
  static const Color darkSurfaceAlt = Color(0xFF1A2537);
  static const Color darkBorder = Color(0xFF233149);
  static const Color darkBorderStrong = Color(0xFF33445E);
  static const Color darkAccent = Color(0xFF2FBFB6);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkTextMuted = Color(0xFF8A97AC);

  // Anlamsal renkler
  static const Color successLight = Color(0xFF047857);
  static const Color successDark = Color(0xFF10B981);
  static const Color warningLight = Color(0xFFB45309);
  static const Color warningDark = Color(0xFFF59E0B);
  static const Color dangerLight = Color(0xFFC93636);
  static const Color dangerDark = Color(0xFFF43F5E);
  static const Color infoLight = Color(0xFF1D4ED8);
  static const Color infoDark = Color(0xFF60A5FA);

  // Yarıçap ölçeği
  static const double rSm = 10;
  static const double rMd = 14;
  static const double rLg = 22;
  static const double rPill = 999;

  // Boşluk ölçeği (4pt / 8pt)
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;

  // Hareket süreleri
  static const Duration mMicro = Duration(milliseconds: 140);
  static const Duration mElement = Duration(milliseconds: 220);
  static const Duration mPage = Duration(milliseconds: 280);

  // Yazı tipleri
  static const String displayFont = 'Sora';
  static const String bodyFont = 'PlusJakartaSans';

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext c) => isDark(c) ? darkBg : lightBg;
  static Color surface(BuildContext c) => isDark(c) ? darkSurface : lightSurface;
  static Color surfaceAlt(BuildContext c) => isDark(c) ? darkSurfaceAlt : lightSurfaceAlt;
  static Color border(BuildContext c) => isDark(c) ? darkBorder : lightBorder;
  static Color borderStrong(BuildContext c) => isDark(c) ? darkBorderStrong : lightBorderStrong;
  static Color ink(BuildContext c) => isDark(c) ? darkText : lightText;
  static Color inkMuted(BuildContext c) => isDark(c) ? darkTextMuted : lightTextMuted;
  static Color accent(BuildContext c) => isDark(c) ? darkAccent : primary;
  static Color actionFill(BuildContext c) => isDark(c) ? darkAccent : primaryAction;
  static Color onActionFill(BuildContext c) => isDark(c) ? darkBg : Colors.white;
  static Color tealTint(BuildContext c) =>
      isDark(c) ? darkAccent.withValues(alpha: 0.16) : softTeal;
  static Color tealInk(BuildContext c) =>
      isDark(c) ? darkAccent : const Color(0xFF005E64);
  static Color success(BuildContext c) => isDark(c) ? successDark : successLight;
  static Color warning(BuildContext c) => isDark(c) ? warningDark : warningLight;
  static Color danger(BuildContext c) => isDark(c) ? dangerDark : dangerLight;
  static Color info(BuildContext c) => isDark(c) ? infoDark : infoLight;

  static TextStyle display(BuildContext c, {double size = 20, Color? color}) => TextStyle(
        fontFamily: displayFont,
        fontSize: size,
        height: 1.18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        color: color ?? ink(c),
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle body(BuildContext c, {double size = 14, FontWeight weight = FontWeight.w500, Color? color}) => TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        height: 1.4,
        fontWeight: weight,
        color: color ?? ink(c),
      );

  static TextStyle caption(BuildContext c, {double size = 12, FontWeight weight = FontWeight.w600, Color? color}) => TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        height: 1.25,
        fontWeight: weight,
        color: color ?? inkMuted(c),
      );

  static Duration motion(BuildContext c, Duration d) {
    final m = MediaQuery.maybeOf(c);
    return (m != null && m.disableAnimations) ? Duration.zero : d;
  }

  static double contrastRatio(Color fg, Color bg) {
    final l1 = fg.computeLuminance();
    final l2 = bg.computeLuminance();
    return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
  }

  static ThemeData lightTheme() => _buildTheme(Brightness.light);
  static ThemeData darkTheme() => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: bodyFont,
      scaffoldBackgroundColor: dark ? darkBg : lightBg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: dark ? darkAccent : primaryAction,
        onPrimary: dark ? darkBg : Colors.white,
        primaryContainer: dark ? const Color(0xFF123736) : softTeal,
        onPrimaryContainer: dark ? darkAccent : const Color(0xFF005E64),
        secondary: dark ? darkAccent : primary,
        onSecondary: dark ? darkBg : Colors.white,
        error: dark ? dangerDark : dangerLight,
        onError: Colors.white,
        surface: dark ? darkSurface : lightSurface,
        onSurface: dark ? darkText : lightText,
        outline: dark ? darkBorder : lightBorder,
      ),
      dividerColor: dark ? darkBorder : lightBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? darkSurfaceAlt : lightSurfaceAlt,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rSm),
          borderSide: BorderSide(color: dark ? darkBorder : lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rSm),
          borderSide: BorderSide(color: dark ? darkBorder : lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rSm),
          borderSide: BorderSide(color: dark ? darkAccent : primary, width: 1.5),
        ),
      ),
    );
  }

  static Widget logo({double size = 30}) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset(
          'assets/branding/official_swan_logo.jpg',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            color: primary,
            alignment: Alignment.center,
            child: Text(
              'S',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.5),
            ),
          ),
        ),
      );
}
