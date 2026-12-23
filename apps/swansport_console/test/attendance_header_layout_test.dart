import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_console/features/schedule/attendance_providers.dart';
import 'package:swansport_console/features/schedule/attendance_screen.dart';
import 'package:swansport_data/swansport_data.dart';

void main() {
  testWidgets('attendance event header fits at desktop height', (tester) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        attendanceEventsProvider.overrideWith((ref) async => [
              EventRow(
                id: 'synthetic-event',
                title: 'U15 Futbol Antrenmanı',
                place: null,
                kind: 'training',
                startsAt: DateTime(2026, 12, 24, 13, 57),
              ),
            ]),
        attendanceAthletesProvider.overrideWith((ref) async => const [
              AthleteRow(id: 'synthetic-athlete', firstName: 'Ada', lastName: 'Yalın'),
            ]),
        attendanceMarksProvider.overrideWith((ref) async => const {}),
      ],
      child: const MaterialApp(home: Scaffold(body: AttendanceScreen())),
    ));
    await tester.pumpAndSettle();

    expect(find.text('U15 Futbol Antrenmanı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
