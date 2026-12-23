import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Erişilebilirlik yardımcıları ve WCAG 2.2 AA kontrast ölçümü.
class SwanAccessibility {
  const SwanAccessibility._();

  static const double minTouchTarget = 48.0;
  static const double aaNormalText = 4.5;
  static const double aaLargeText = 3.0;

  static double contrastRatio(Color foreground, Color background) {
    final l1 = foreground.computeLuminance();
    final l2 = background.computeLuminance();
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static bool passesAA(Color fg, Color bg, {bool largeText = false}) {
    return contrastRatio(fg, bg) >= (largeText ? aaLargeText : aaNormalText);
  }
}
