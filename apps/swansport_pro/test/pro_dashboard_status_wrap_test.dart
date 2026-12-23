import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:swansport_data/swansport_data.dart';
import 'package:swansport_pro/features/dashboard/pro_dashboard_screen.dart';
import 'package:swansport_pro/features/operations/pro_club_context_selector.dart';
import 'package:swansport_pro/features/operations/pro_tasks_controller.dart';

void main() {
  testWidgets('mobile status chips keep notification label inside viewport',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final session = Session(
      accessToken: 'local-test-token',
      tokenType: 'bearer',
      user: User(
        id: 'status-wrap-user',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-12-23',
      ),
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authSessionProvider.overrideWith((ref) => Stream.value(session)),
        swanAccessProvider.overrideWithValue(const SwanAccess(
          isPlatformAdmin: false,
          clubRole: 'club_admin',
          coachLevel: 0,
          athleteKind: null,
        )),
        proAuthorizedClubsProvider.overrideWithValue(const AsyncData([
          ClubRef(id: 'club-1', name: 'Swan Akademi', role: 'club_admin'),
        ])),
        activeClubProvider.overrideWith((ref) async => const ClubRef(
              id: 'club-1',
              name: 'Swan Akademi',
              role: 'club_admin',
            )),
        proPendingTasksCountProvider.overrideWith((ref) async => 0),
        proUnreadNotificationsCountProvider.overrideWith((ref) async => 1),
      ],
      child: const MaterialApp(home: ProDashboardScreen()),
    ));
    await tester.pumpAndSettle();

    final first = tester.getRect(find.text('0 görev'));
    final notification = tester.getRect(find.text('1 yeni'));
    expect(notification.top, first.top);
    expect(notification.right, lessThanOrEqualTo(390));
    expect(tester.takeException(), isNull);
  });
}
