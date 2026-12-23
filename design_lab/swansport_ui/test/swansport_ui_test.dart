import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_ui/demo_data/demo_controller.dart';
import 'package:swansport_ui/demo_data/demo_dataset.dart';
import 'package:swansport_ui/design_system/components/swan_design_system.dart';
import 'package:swansport_ui/main.dart';
import 'package:swansport_ui/shared/tr_format.dart';

void main() {
  group('Birim Doğrulamaları (Türkçe Biçim, Sentetik Veri, Kontrast)', () {
    test('Türkçe para, tarih ve saat biçimlendirme doğru', () {
      expect(TrFormat.currency(15500), '15.500,00 TL');
      expect(TrFormat.currency(4500), '4.500,00 TL');
      expect(TrFormat.currency(20000), '20.000,00 TL');
      expect(TrFormat.date(DateTime(2026, 12, 24)), '24 Aralık 2026');
      expect(TrFormat.time(DateTime(2026, 12, 24, 18, 30)), '18:30');
    });

    test('Ana kabul senaryosu sayıları tutarlı (20 sporcu, 18 Var / 2 Yok, 15.500 / 4.500 TL)', () {
      final ctrl = DemoController();
      expect(ctrl.athletes.length, 20);
      expect(ctrl.presentCount, 18);
      expect(ctrl.absentCount, 2);
      expect(ctrl.attendanceRatePercent, 90);
      expect(ctrl.totalAccrued, 20000);
      expect(ctrl.totalCollected, 15500);
      expect(ctrl.totalOutstanding, 4500);

      ctrl.switchClub(DemoClubId.novaSpor);
      expect(ctrl.activeClub.name, 'Nova Spor');
      expect(ctrl.totalCollected, 15500);
      expect(ctrl.totalOutstanding, 4500);
    });

    test('Kısmi ödeme simülasyonu bakiyeyi günceller', () {
      final ctrl = DemoController();
      final debtor = ctrl.athletes.firstWhere((a) => !a.isPaid);
      final before = ctrl.totalCollected;
      ctrl.recordPaymentSimulated(debtor.id, 500, 'Havale');
      expect(ctrl.totalCollected, before + 500);
      expect(ctrl.totalOutstanding, 4000);
    });

    test('WCAG 2.2 AA kontrast kontrolleri (Light & Dark)', () {
      expect(
        SwanAccessibility.passesAA(SwanSemanticColors.light.textPrimary, SwanSemanticColors.light.surface),
        isTrue,
      );
      expect(
        SwanAccessibility.passesAA(SwanSemanticColors.light.onBrandPrimary, SwanSemanticColors.light.brandPrimary),
        isTrue,
      );
      expect(
        SwanAccessibility.passesAA(SwanSemanticColors.dark.textPrimary, SwanSemanticColors.dark.surface),
        isTrue,
      );
    });
  });

  group('Widget ve Etkileşim Yolculukları', () {
    testWidgets('Pro canlı yoklama: 18 Var / 2 Yok görünür ve Tümü Var çalışır', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const SwanSportUiLabApp(initialSurface: PreviewSurface.pro));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Yoklama'));
      await tester.pumpAndSettle();

      expect(find.text('Var: 18'), findsOneWidget);
      expect(find.text('Yok: 2'), findsOneWidget);

      await tester.tap(find.text('Tümü Var'));
      await tester.pumpAndSettle();

      expect(find.text('Var: 20'), findsOneWidget);
      expect(find.text('Yok: 0'), findsOneWidget);
    });

    testWidgets('Console panel -> Finans -> CSV Sihirbazı akışı taşmasız çalışır', (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const SwanSportUiLabApp(initialSurface: PreviewSurface.console));
      await tester.pumpAndSettle();

      expect(find.text('Swan Akademi — Genel Bakış'), findsOneWidget);
      expect(find.textContaining('15.500'), findsWidgets);

      await tester.tap(find.text('Finans & Aidat'));
      await tester.pumpAndSettle();
      expect(find.text('Finans ve Aidat Yönetimi'), findsOneWidget);

      await tester.tap(find.text('CSV İçe Aktar'));
      await tester.pumpAndSettle();
      expect(find.text('CSV Sporcu İçe Aktarma Sihirbazı'), findsOneWidget);
      await tester.tap(find.text('Doğrulamaya geç'));
      await tester.pumpAndSettle();
      expect(find.textContaining('18 geçerli'), findsOneWidget);
    });

    testWidgets('App mobil Veli ana sayfa + Koyu tema geçişi taşmasız', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const SwanSportUiLabApp(initialSurface: PreviewSurface.app));
      await tester.pumpAndSettle();

      expect(find.text('SIRADAKİ ANTRENMAN'), findsOneWidget);
      await tester.ensureVisible(find.text('Açık'));
      await tester.tap(find.text('Açık'));
      await tester.pumpAndSettle();
      expect(find.text('Koyu'), findsOneWidget);
    });
  });
}
