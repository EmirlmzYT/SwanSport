import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_ui/concepts/shared/concept_models.dart';
import 'package:swansport_ui/concepts/studio/concept_renderer.dart';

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

    const base = '../../docs/delivery/phase-2-ui/concepts/screenshots';
    for (final sub in [
      'A-classic/app',
      'A-classic/pro',
      'A-classic/console',
      'B-glass/app',
      'B-glass/pro',
      'B-glass/console',
      'C-athletic/app',
      'C-athletic/pro',
      'C-athletic/console',
      'navigation',
      'headers',
      'sidebars',
      'responsive',
    ]) {
      Directory('$base/$sub').createSync(recursive: true);
    }
  });

  testWidgets('SS-P2-002: 18 zorunlu konsept görseli (Light & Dark, temiz mod) + varyant ve taşma testleri', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    const rel = '../../../docs/delivery/phase-2-ui/concepts/screenshots';

    Future<void> capture({
      required ConceptProduct product,
      required ConceptStyle style,
      required Size size,
      required ThemeMode mode,
      required String outPath,
      HeaderVariant? header,
      NavVariant? nav,
      SidebarVariant? sidebar,
      ToolbarVariant? toolbar,
      ConceptRole role = ConceptRole.coach,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      final h = header ?? switch (style) { ConceptStyle.classic => HeaderVariant.headerA, ConceptStyle.glass => HeaderVariant.headerB, ConceptStyle.athletic => HeaderVariant.headerC };
      final n = nav ?? switch (style) { ConceptStyle.classic => NavVariant.navA, ConceptStyle.glass => NavVariant.navB, ConceptStyle.athletic => NavVariant.navC };
      final s = sidebar ?? switch (style) { ConceptStyle.classic => SidebarVariant.sidebarA, ConceptStyle.glass => SidebarVariant.sidebarB, ConceptStyle.athletic => SidebarVariant.sidebarC };
      final t = toolbar ?? switch (style) { ConceptStyle.classic => ToolbarVariant.toolbarA, ConceptStyle.glass => ToolbarVariant.toolbarB, ConceptStyle.athletic => ToolbarVariant.toolbarC };
      final effectiveRole = product == ConceptProduct.console ? ConceptRole.manager : (product == ConceptProduct.app ? ConceptRole.athlete : role);

      await tester.pumpWidget(
        RepaintBoundary(
          key: ValueKey('rb-$outPath'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData.light(useMaterial3: true),
            darkTheme: ThemeData.dark(useMaterial3: true),
            themeMode: mode,
            home: ConceptSurfaceRenderer(
              key: ValueKey('surf-$outPath'),
              product: product,
              style: style,
              data: ConceptViewData.synthetic(role: effectiveRole),
              headerVariant: h,
              navVariant: n,
              sidebarVariant: s,
              toolbarVariant: t,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final ctx = tester.element(find.byType(ConceptSurfaceRenderer).first);
        await precacheImage(const AssetImage('assets/branding/official_swan_logo.jpg'), ctx);
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Taşma olmamalı: $outPath');
      await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('$rel/$outPath'));
    }

    // 18 Zorunlu Ana Görsel (A1..C3 x Light/Dark)
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final m = mode == ThemeMode.dark ? 'dark' : 'light';
      // Concept A — Classic
      await capture(product: ConceptProduct.app, style: ConceptStyle.classic, size: const Size(390, 844), mode: mode, outPath: 'A-classic/app/A1-app-$m-390x844.png');
      await capture(product: ConceptProduct.pro, style: ConceptStyle.classic, size: const Size(390, 844), mode: mode, outPath: 'A-classic/pro/A2-pro-$m-390x844.png');
      await capture(product: ConceptProduct.console, style: ConceptStyle.classic, size: const Size(1440, 900), mode: mode, outPath: 'A-classic/console/A3-console-$m-1440x900.png');
      // Concept B — Glass
      await capture(product: ConceptProduct.app, style: ConceptStyle.glass, size: const Size(390, 844), mode: mode, outPath: 'B-glass/app/B1-app-$m-390x844.png');
      await capture(product: ConceptProduct.pro, style: ConceptStyle.glass, size: const Size(390, 844), mode: mode, outPath: 'B-glass/pro/B2-pro-$m-390x844.png');
      await capture(product: ConceptProduct.console, style: ConceptStyle.glass, size: const Size(1440, 900), mode: mode, outPath: 'B-glass/console/B3-console-$m-1440x900.png');
      // Concept C — Athletic
      await capture(product: ConceptProduct.app, style: ConceptStyle.athletic, size: const Size(390, 844), mode: mode, outPath: 'C-athletic/app/C1-app-$m-390x844.png');
      await capture(product: ConceptProduct.pro, style: ConceptStyle.athletic, size: const Size(390, 844), mode: mode, outPath: 'C-athletic/pro/C2-pro-$m-390x844.png');
      await capture(product: ConceptProduct.console, style: ConceptStyle.athletic, size: const Size(1440, 900), mode: mode, outPath: 'C-athletic/console/C3-console-$m-1440x900.png');
    }

    // Mix-and-match + responsive ek görseller
    await capture(
      product: ConceptProduct.app,
      style: ConceptStyle.athletic,
      header: HeaderVariant.headerB,
      nav: NavVariant.navB,
      size: const Size(390, 844),
      mode: ThemeMode.light,
      outPath: 'navigation/mix-app-C-headerB-navB-390x844.png',
    );
    await capture(
      product: ConceptProduct.console,
      style: ConceptStyle.athletic,
      sidebar: SidebarVariant.sidebarB,
      toolbar: ToolbarVariant.toolbarA,
      size: const Size(1440, 900),
      mode: ThemeMode.light,
      outPath: 'sidebars/mix-console-C-sidebarB-toolbarA-1440x900.png',
    );
    await capture(
      product: ConceptProduct.pro,
      style: ConceptStyle.classic,
      size: const Size(320, 568),
      mode: ThemeMode.light,
      outPath: 'responsive/A2-pro-320x568.png',
    );
  });
}
