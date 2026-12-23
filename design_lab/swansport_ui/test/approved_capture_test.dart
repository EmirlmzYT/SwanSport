import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_ui/approved/adapters/approved_preview_adapter.dart';
import 'package:swansport_ui/approved/foundation/approved_tokens.dart';
import 'package:swansport_ui/approved/models/approved_models.dart';
import 'package:swansport_ui/approved/preview/approved_preview_hub.dart';
import 'package:swansport_ui/approved/products/app/approved_app_shell.dart';
import 'package:swansport_ui/approved/products/console/approved_console_shell.dart';
import 'package:swansport_ui/approved/products/pro/approved_pro_shell.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final f = File(p);
    if (f.existsSync()) {
      final bytes = await f.readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFont('PlusJakartaSans', [
      'assets/fonts/PlusJakartaSans-Regular.ttf',
      'assets/fonts/PlusJakartaSans-Medium.ttf',
      'assets/fonts/PlusJakartaSans-SemiBold.ttf',
      'assets/fonts/PlusJakartaSans-Bold.ttf',
      'assets/fonts/PlusJakartaSans-ExtraBold.ttf',
    ]);
    await _loadFont('Sora', [
      'assets/fonts/Sora-Regular.ttf',
      'assets/fonts/Sora-Medium.ttf',
      'assets/fonts/Sora-SemiBold.ttf',
      'assets/fonts/Sora-Bold.ttf',
      'assets/fonts/Sora-ExtraBold.ttf',
    ]);
    final which = await Process.run('where', ['flutter']);
    final firstLine = which.stdout.toString().trim().split('\n').first.trim();
    if (firstLine.isNotEmpty) {
      final sdkRoot = File(firstLine).parent.parent.path;
      await _loadFont('MaterialIcons', [
        '$sdkRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
    }
    const base = '../../docs/delivery/phase-2-ui/approved/screenshots';
    for (final sub in ['app', 'pro', 'console', 'dark-mode', 'responsive', 'interactions']) {
      Directory('$base/$sub').createSync(recursive: true);
    }
  });

  group('SS-P2-003 Birim ve Mimari Kontroller', () {
    test('76 ekran envanteri eksiksiz (23 App + 25 Pro + 28 Console)', () {
      expect(kAppScreens.length, 23);
      expect(kProScreens.length, 25);
      expect(kConsoleScreens.length, 28);
      expect(kAppScreens.length + kProScreens.length + kConsoleScreens.length, 76);
    });

    test('Düzeltilmiş kısmi ödeme sınıflandırması (1.000 TL borç, 500 TL ödeme => Kısmi ödeme)', () {
      final partial = PaymentOutcome.compute(1000, 500);
      expect(partial.classification, PaymentClassification.partial);
      expect(partial.label, 'Kısmi ödeme');
      expect(partial.remainingAfter, 500);

      final full = PaymentOutcome.compute(1000, 1000);
      expect(full.classification, PaymentClassification.full);
      expect(full.label, 'Tam ödeme');
      expect(full.remainingAfter, 0);
    });

    test('Sentetik veri tutarlılığı (20 sporcu, 18 Var / 2 Yok, 20.000 / 15.500 / 4.500 TL)', () {
      final adapter = ApprovedPreviewAdapter();
      final s = adapter.state;
      expect(s.athletes.length, 20);
      expect(s.presentCount, 18);
      expect(s.absentCount, 2);
      expect(s.attendanceRate, 90);
      expect(s.totalAccrued, 20000);
      expect(s.totalCollected, 15500);
      expect(s.totalOutstanding, 4500);

      final debtor = s.athletes.firstWhere((a) => a.outstanding == 1000);
      final res = adapter.recordPayment(debtor.id, 500, 'Havale');
      expect(res.label, 'Kısmi ödeme');
      expect(adapter.state.totalCollected, 16000);
      expect(adapter.state.totalOutstanding, 4000);
    });

    test('WCAG 2.2 AA kontrast doğrulaması', () {
      expect(ApprovedTokens.contrastRatio(ApprovedTokens.lightText, ApprovedTokens.lightSurface) >= 4.5, isTrue);
      expect(ApprovedTokens.contrastRatio(Colors.white, ApprovedTokens.primaryAction) >= 4.5, isTrue);
      expect(ApprovedTokens.contrastRatio(ApprovedTokens.darkText, ApprovedTokens.darkSurface) >= 4.5, isTrue);
    });
  });

  testWidgets('SS-P2-003: 9 ekran boyutunda sıfır RenderFlex taşması', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    const vps = [
      (320.0, 568.0, ApprovedProduct.pro),
      (360.0, 800.0, ApprovedProduct.app),
      (390.0, 844.0, ApprovedProduct.app),
      (430.0, 932.0, ApprovedProduct.pro),
      (768.0, 1024.0, ApprovedProduct.console),
      (1024.0, 768.0, ApprovedProduct.console),
      (1366.0, 768.0, ApprovedProduct.console),
      (1440.0, 900.0, ApprovedProduct.console),
      (1920.0, 1080.0, ApprovedProduct.console),
    ];
    for (final vp in vps) {
      tester.view.physicalSize = Size(vp.$1, vp.$2);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ApprovedTokens.lightTheme(),
          home: ApprovedPreviewHub(
            key: ValueKey('vp-${vp.$1}-${vp.$2}-${vp.$3.name}'),
            initialProduct: vp.$3,
            cleanMode: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Taşma olmamalı: ${vp.$1}x${vp.$2}');
    }
  });

  testWidgets('SS-P2-003: Onaylı nihai temiz ekran görüntüleri (Light & Dark)', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    const rel = '../../../docs/delivery/phase-2-ui/approved/screenshots';

    Future<void> capture(ApprovedProduct product, String screenId, Size size, ThemeMode mode, String outPath) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        RepaintBoundary(
          key: ValueKey('rb-$outPath'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ApprovedTokens.lightTheme(),
            darkTheme: ApprovedTokens.darkTheme(),
            themeMode: mode,
            home: ApprovedPreviewHub(
              key: ValueKey('hub-$outPath'),
              initialProduct: product,
              initialScreenId: screenId,
              initialThemeMode: mode,
              cleanMode: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final ctx = tester.element(find.byType(ApprovedPreviewHub).first);
        await precacheImage(const AssetImage('assets/branding/official_swan_logo.jpg'), ctx);
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Taşma olmamalı: $outPath');
      await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('$rel/$outPath'));
    }

    await capture(ApprovedProduct.app, 'APP-05', const Size(390, 844), ThemeMode.light, 'app/app-b1-home-light-390x844.png');
    await capture(ApprovedProduct.app, 'APP-05', const Size(390, 844), ThemeMode.dark, 'dark-mode/app-b1-home-dark-390x844.png');
    await capture(ApprovedProduct.app, 'APP-10', const Size(390, 844), ThemeMode.light, 'app/app-b1-parent-light-390x844.png');

    await capture(ApprovedProduct.pro, 'PRO-02', const Size(390, 844), ThemeMode.light, 'pro/pro-b2a2-dashboard-light-390x844.png');
    await capture(ApprovedProduct.pro, 'PRO-02', const Size(390, 844), ThemeMode.dark, 'dark-mode/pro-b2a2-dashboard-dark-390x844.png');
    await capture(ApprovedProduct.pro, 'PRO-06', const Size(390, 844), ThemeMode.light, 'pro/pro-b2a2-attendance-light-390x844.png');
    await capture(ApprovedProduct.pro, 'PRO-06', const Size(320, 568), ThemeMode.light, 'responsive/pro-attendance-320x568.png');
    await capture(ApprovedProduct.pro, 'PRO-20', const Size(390, 844), ThemeMode.light, 'interactions/pro-payment-entry-390x844.png');

    await capture(ApprovedProduct.console, 'CONSOLE-02', const Size(1440, 900), ThemeMode.light, 'console/console-b3c3-dashboard-light-1440x900.png');
    await capture(ApprovedProduct.console, 'CONSOLE-02', const Size(1440, 900), ThemeMode.dark, 'dark-mode/console-b3c3-dashboard-dark-1440x900.png');
    await capture(ApprovedProduct.console, 'CONSOLE-15', const Size(1440, 900), ThemeMode.light, 'console/console-attendance-matrix-1440x900.png');
    await capture(ApprovedProduct.console, 'CONSOLE-17', const Size(1440, 900), ThemeMode.light, 'console/console-finance-1440x900.png');
    await capture(ApprovedProduct.console, 'CONSOLE-07', const Size(1440, 900), ThemeMode.light, 'interactions/console-csv-wizard-1440x900.png');
    await capture(ApprovedProduct.console, 'CONSOLE-24', const Size(1440, 900), ThemeMode.light, 'interactions/console-onboarding-1440x900.png');
  });
}
