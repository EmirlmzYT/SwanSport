import 'package:flutter/material.dart';

/// Zorunlu SwanSport Tasarım DNA'sı (4b61bf31bbf6387d422d1c17575b1dbc9c084ee9).
/// Tüm 9 konsept bu ortak marka kimliğini, yazı tiplerini ve renkleri paylaşır.
class SwanDna {
  const SwanDna._();

  // Açık tema
  static const Color primary = Color(0xFF008C95);
  static const Color primaryAction = Color(0xFF00767E);
  static const Color softTeal = Color(0xFFD7F4F3);
  static const Color lightBg = Color(0xFFF4F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF1F5F8);
  static const Color lightBorder = Color(0xFFEAEEF3);
  static const Color lightText = Color(0xFF111827);
  static const Color lightTextMuted = Color(0xFF636B77);

  // Koyu tema
  static const Color darkBg = Color(0xFF0A111E);
  static const Color darkSurface = Color(0xFF1B273A);
  static const Color darkSurfaceAlt = Color(0xFF1A2537);
  static const Color darkBorder = Color(0xFF233149);
  static const Color darkAccent = Color(0xFF2FBFB6);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkTextMuted = Color(0xFF8A97AC);

  // Anlamsal renkler
  static const Color success = Color(0xFF047857);
  static const Color successBright = Color(0xFF10B981);
  static const Color warning = Color(0xFFD9860B);
  static const Color danger = Color(0xFFC93636);
  static const Color dangerDark = Color(0xFFF43F5E);
  static const Color info = Color(0xFF2563EB);

  // Yarıçap ölçeği
  static const double rSm = 10;
  static const double rMd = 14;
  static const double rLg = 22;

  // Yazı tipleri (mevcut proje fontları)
  static const String displayFont = 'Sora';
  static const String bodyFont = 'PlusJakartaSans';

  static Color bg(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkBg : lightBg;

  static Color surface(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkSurface : lightSurface;

  static Color surfaceAlt(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkSurfaceAlt : lightSurfaceAlt;

  static Color border(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkBorder : lightBorder;

  static Color ink(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkText : lightText;

  static Color inkMuted(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkTextMuted : lightTextMuted;

  static Color accent(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkAccent : primary;

  static Color actionFill(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkAccent : primaryAction;

  static Color onActionFill(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkBg : Colors.white;

  static Color tealTint(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark
          ? darkAccent.withValues(alpha: 0.16)
          : softTeal;

  static Color tealInk(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkAccent : const Color(0xFF005E64);

  static Color dangerColor(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? dangerDark : danger;

  static Color successColor(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? successBright : success;

  static TextStyle display(BuildContext ctx, {double size = 22, Color? color}) =>
      TextStyle(
        fontFamily: displayFont,
        fontSize: size,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: color ?? ink(ctx),
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle body(BuildContext ctx, {double size = 14, FontWeight weight = FontWeight.w500, Color? color}) =>
      TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        height: 1.4,
        fontWeight: weight,
        color: color ?? ink(ctx),
      );

  static TextStyle caption(BuildContext ctx, {double size = 12, FontWeight weight = FontWeight.w600, Color? color}) =>
      TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        height: 1.25,
        fontWeight: weight,
        color: color ?? inkMuted(ctx),
      );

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
            child: Text('S', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.5)),
          ),
        ),
      );
}
