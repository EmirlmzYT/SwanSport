import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_ui/approved/adapters/approved_preview_adapter.dart';
import 'package:swansport_ui/approved/foundation/approved_tokens.dart';
import 'package:swansport_ui/approved/models/approved_models.dart';
import 'package:swansport_ui/approved/products/app/approved_app_shell.dart';
import 'package:swansport_ui/approved/products/console/approved_console_shell.dart';
import 'package:swansport_ui/approved/products/pro/approved_pro_shell.dart';

void main() {
  testWidgets('76/76 ekran tek tek render edilir ve sıfır taşma/istisna verir', (tester) async {
    final adapter = ApprovedPreviewAdapter()..setRole(ApprovedRole.manager);
    addTearDown(tester.view.resetPhysicalSize);

    // 23 App screens
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    for (final scr in kAppScreens) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ApprovedTokens.lightTheme(),
          home: ApprovedAppShell(
            key: ValueKey('app-${scr.id}'),
            state: adapter.state,
            initialScreenId: scr.id,
            onToggleLike: adapter.toggleLike,
            onSelectChild: adapter.setSelectedChild,
            onSwitchClub: adapter.switchClub,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'App ekran hatası: ${scr.id}');
    }

    // 25 Pro screens
    for (final scr in kProScreens) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ApprovedTokens.lightTheme(),
          home: ApprovedProShell(
            key: ValueKey('pro-${scr.id}'),
            state: adapter.state,
            initialScreenId: scr.id,
            initialSelectedAthleteId: adapter.state.athletes[1].id,
            onSetAttendance: adapter.setAttendance,
            onMarkAllPresent: adapter.markAllPresent,
            onSaveAttendance: adapter.saveAttendance,
            onRecordPayment: adapter.recordPayment,
            onSelectTeam: adapter.setActiveTeam,
            onSwitchClub: adapter.switchClub,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Pro ekran hatası: ${scr.id}');
    }

    // 28 Console screens
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    for (final scr in kConsoleScreens) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ApprovedTokens.lightTheme(),
          home: ApprovedConsoleShell(
            key: ValueKey('con-${scr.id}'),
            state: adapter.state,
            initialScreenId: scr.id,
            initialSelectedAthleteId: adapter.state.athletes[1].id,
            initialSelectedTeamId: adapter.state.teams.first.id,
            initialSelectedTransactionId: adapter.state.transactions.first.id,
            onRecordPayment: adapter.recordPayment,
            onSwitchClub: adapter.switchClub,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Console ekran hatası: ${scr.id}');
    }
  });

  testWidgets('Regresyon: Pro PRO-10 seçili 2. sporcuyu gösterir (.first fallback yok)', (tester) async {
    final adapter = ApprovedPreviewAdapter();
    final second = adapter.state.athletes[1];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: ApprovedTokens.lightTheme(),
        home: ApprovedProShell(
          state: adapter.state,
          initialScreenId: 'PRO-10',
          initialSelectedAthleteId: second.id,
          onSetAttendance: adapter.setAttendance,
          onMarkAllPresent: adapter.markAllPresent,
          onSaveAttendance: adapter.saveAttendance,
          onRecordPayment: adapter.recordPayment,
          onSelectTeam: adapter.setActiveTeam,
          onSwitchClub: adapter.switchClub,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(second.name), findsOneWidget);
    expect(find.text(adapter.state.athletes.first.name), findsNothing);
  });

  testWidgets('Regresyon: Console CONSOLE-02 katılım (%90) ve tahsilatı (%77.5) ayrı gösterir', (tester) async {
    final adapter = ApprovedPreviewAdapter()..setRole(ApprovedRole.manager);
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: ApprovedTokens.lightTheme(),
        home: ApprovedConsoleShell(
          state: adapter.state,
          initialScreenId: 'CONSOLE-02',
          onRecordPayment: adapter.recordPayment,
          onSwitchClub: adapter.switchClub,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('%90'), findsWidgets);
    expect(find.textContaining('77.5'), findsWidgets);
    expect(find.text('Bugünkü Oturumlar (24 Aralık)'), findsOneWidget);
    expect(find.text('Yaklaşan Etkinlikler'), findsOneWidget);
  });

  testWidgets('Regresyon: Console CSV sihirbazı (4 adım) ve Onboarding (9 adım) çalışır', (tester) async {
    final adapter = ApprovedPreviewAdapter()..setRole(ApprovedRole.manager);
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: ApprovedTokens.lightTheme(),
        home: ApprovedConsoleShell(
          state: adapter.state,
          initialScreenId: 'CONSOLE-07',
          onRecordPayment: adapter.recordPayment,
          onSwitchClub: adapter.switchClub,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Adım 1 / 4'), findsOneWidget);
    await tester.tap(find.text('Sütun Eşlemeye Geç'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Adım 2 / 4'), findsOneWidget);
    await tester.tap(find.text('Satırları Doğrula'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yinelenen: 1'), findsOneWidget);
    expect(find.textContaining('Hatalı: 1'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: ApprovedTokens.lightTheme(),
        home: ApprovedConsoleShell(
          key: const ValueKey('onboarding-test'),
          state: adapter.state,
          initialScreenId: 'CONSOLE-24',
          onRecordPayment: adapter.recordPayment,
          onSwitchClub: adapter.switchClub,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Adım 1 / 9'), findsOneWidget);
    await tester.tap(find.text('İleri'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Adım 2 / 9'), findsOneWidget);
  });
}
