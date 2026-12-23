import 'package:flutter/material.dart';

/// SwanSport hareket (motion) süreleri ve eğrileri.
class SwanMotion {
  const SwanMotion._();

  static const Duration micro = Duration(milliseconds: 140);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration screen = Duration(milliseconds: 260);
  static const Duration skeleton = Duration(milliseconds: 1100);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubic;

  /// Reduced motion tercihini dikkate alarak süre döndürür.
  static Duration resolve(BuildContext context, Duration preferred) {
    final media = MediaQuery.maybeOf(context);
    if (media != null && media.disableAnimations) {
      return Duration.zero;
    }
    return preferred;
  }
}
