import 'package:flutter/material.dart';

/// 8 noktalı (4 nokta ince ayarlı) boşluk sistemi.
class SwanSpacingTokens {
  const SwanSpacingTokens._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double section = 48;

  static const EdgeInsets pageMobile = EdgeInsets.symmetric(horizontal: 16, vertical: 16);
  static const EdgeInsets pageDesktop = EdgeInsets.symmetric(horizontal: 24, vertical: 20);
  static const EdgeInsets cardCompact = EdgeInsets.all(12);
  static const EdgeInsets card = EdgeInsets.all(16);
  static const EdgeInsets cardSpacious = EdgeInsets.all(20);
}

/// Köşe yarıçapı belirteçleri — orijinal SwanProductRadius (sm: 10, md: 14, lg: 22).
class SwanRadiusTokens {
  const SwanRadiusTokens._();

  static const double xs = 8;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 22;
  static const double xl = 22;
  static const double pill = 999;

  static final BorderRadius card = BorderRadius.circular(md);
  static final BorderRadius control = BorderRadius.circular(sm);
  static const BorderRadius sheet = BorderRadius.vertical(top: Radius.circular(lg));
}

/// Gölgeler — yalnızca gerçek yükseltme gereken katmanlarda kullanılır.
class SwanShadowTokens {
  const SwanShadowTokens._();

  static List<BoxShadow> subtle(Brightness brightness) => brightness == Brightness.dark
      ? const [
          BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2)),
        ]
      : const [
          BoxShadow(color: Color(0x0D0B1526), blurRadius: 8, offset: Offset(0, 2)),
        ];

  static List<BoxShadow> elevated(Brightness brightness) => brightness == Brightness.dark
      ? const [
          BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 8)),
        ]
      : const [
          BoxShadow(color: Color(0x140B1526), blurRadius: 20, offset: Offset(0, 8)),
        ];
}
