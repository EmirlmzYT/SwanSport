import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swansport_product_ui/swansport_product_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('shared colors keep readable ink and distinct semantic states', () {
    expect(SwanProductColors.lightInk.computeLuminance(), lessThan(0.1));
    expect(SwanProductColors.darkInk.computeLuminance(), greaterThan(0.9));
    expect(
      SwanProductColors.lightBackground,
      isNot(SwanProductColors.darkBackground),
    );
    expect(SwanProductColors.success, isNot(SwanProductColors.danger));
    expect(SwanProductColors.warning, isNot(SwanProductColors.danger));
  });

  testWidgets('shared typography renders in both App and Pro colors',
      (tester) async {
    for (final color in [
      SwanProductColors.lightInk,
      SwanProductColors.darkInk,
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Text('Başlık', style: SwanProductType.h2(color)),
                Text('İçerik', style: SwanProductType.body(color)),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Başlık'), findsOneWidget);
      expect(find.text('İçerik'), findsOneWidget);
      final heading = tester.widget<Text>(find.text('Başlık'));
      final body = tester.widget<Text>(find.text('İçerik'));
      expect(heading.style!.fontSize, 22);
      expect(body.style!.fontSize, 16);
      expect(heading.style!.color, color);
      expect(body.style!.color, color);
    }
  });
}
