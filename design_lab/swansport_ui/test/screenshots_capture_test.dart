import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_ui/demo_data/demo_controller.dart';
import 'package:swansport_ui/main.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final file = File(p);
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
  }
  await loader.load();
}

/// Çoklu ekran boyutu (responsive) taşma testleri ve gerçek Flutter ekran görüntüsü üretimi.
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
    // Flutter SDK'dan gerçek MaterialIcons fontunu yükle (kare kutu görünümünü önler)
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null) {
      await _loadFont('MaterialIcons', [
        '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
    } else {
      final which = await Process.run('where', ['flutter']);
      final firstLine = which.stdout.toString().trim().split('\n').first.trim();
      if (firstLine.isNotEmpty) {
        final sdkRoot = File(firstLine).parent.parent.path;
        await _loadFont('MaterialIcons', [
          '$sdkRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ]);
      }
    }

    final base = Directory('../../docs/delivery/phase-2-ui/screenshots');
    for (final sub in ['app', 'pro', 'console', 'design-system', 'responsive', 'dark-mode']) {
      Directory('${base.path}/$sub').createSync(recursive: true);
    }
  });

  testWidgets('Responsive matris: 9 ekran boyutunda sıfır RenderFlex taşması', (tester) async {
    const viewports = [
      (320.0, 568.0, PreviewSurface.pro),
      (360.0, 800.0, PreviewSurface.app),
      (390.0, 844.0, PreviewSurface.app),
      (430.0, 932.0, PreviewSurface.pro),
      (768.0, 1024.0, PreviewSurface.console),
      (1024.0, 768.0, PreviewSurface.console),
      (1366.0, 768.0, PreviewSurface.console),
      (1440.0, 900.0, PreviewSurface.console),
      (1920.0, 1080.0, PreviewSurface.console),
    ];

    addTearDown(tester.view.resetPhysicalSize);
    for (final vp in viewports) {
      tester.view.physicalSize = Size(vp.$1, vp.$2);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        SwanSportUiLabApp(
          key: ValueKey('vp-${vp.$1}-${vp.$2}-${vp.$3.name}'),
          initialSurface: vp.$3,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Taşma olmamalı: ${vp.$1}x${vp.$2}');
    }
  });

  testWidgets('Gerçek Flutter ekran görüntüleri üret (App, Pro, Console, Galeri, Koyu Tema)', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    const out = '../../../../docs/delivery/phase-2-ui/screenshots';
    // Relative to test/ file location: design_lab/swansport_ui/test -> ../../.. -> repo root
    const rel = '../../../docs/delivery/phase-2-ui/screenshots';

    Future<void> capture(PreviewSurface surface, Size size, ThemeMode mode, String path, {String? tapLabel}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        RepaintBoundary(
          key: ValueKey('cap-$path'),
          child: SwanSportUiLabApp(
            key: ValueKey('app-$path'),
            initialSurface: surface,
            initialThemeMode: mode,
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (tapLabel != null) {
        await tester.tap(find.text(tapLabel).first);
        await tester.pumpAndSettle();
      }
      await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('$rel/$path'));
      expect(out, isNotEmpty);
    }

    await capture(PreviewSurface.app, const Size(390, 844), ThemeMode.light, 'app/app-home-390x844.png');
    await capture(PreviewSurface.app, const Size(390, 844), ThemeMode.dark, 'dark-mode/app-home-dark-390x844.png');
    await capture(PreviewSurface.app, const Size(390, 844), ThemeMode.light, 'app/app-social-390x844.png', tapLabel: 'Akış');

    await capture(PreviewSurface.pro, const Size(390, 844), ThemeMode.light, 'pro/pro-dashboard-390x844.png');
    await capture(PreviewSurface.pro, const Size(390, 844), ThemeMode.light, 'pro/pro-attendance-390x844.png', tapLabel: 'Yoklama');
    await capture(PreviewSurface.pro, const Size(390, 844), ThemeMode.dark, 'dark-mode/pro-attendance-dark-390x844.png', tapLabel: 'Yoklama');
    await capture(PreviewSurface.pro, const Size(320, 568), ThemeMode.light, 'responsive/pro-attendance-320x568.png', tapLabel: 'Yoklama');

    await capture(PreviewSurface.console, const Size(1366, 768), ThemeMode.light, 'console/console-dashboard-1366x768.png');
    await capture(PreviewSurface.console, const Size(1366, 768), ThemeMode.dark, 'dark-mode/console-dashboard-dark-1366x768.png');
    await capture(PreviewSurface.console, const Size(1366, 768), ThemeMode.light, 'console/console-athletes-1366x768.png', tapLabel: 'Sporcular');
    await capture(PreviewSurface.console, const Size(1366, 768), ThemeMode.light, 'console/console-attendance-matrix-1366x768.png', tapLabel: 'Yoklama Matrisi');
    await capture(PreviewSurface.console, const Size(1366, 768), ThemeMode.light, 'console/console-finance-1366x768.png', tapLabel: 'Finans & Aidat');

    await capture(PreviewSurface.gallery, const Size(1280, 900), ThemeMode.light, 'design-system/gallery-light-1280x900.png');
    await capture(PreviewSurface.gallery, const Size(1280, 900), ThemeMode.dark, 'dark-mode/gallery-dark-1280x900.png');
  });
}
