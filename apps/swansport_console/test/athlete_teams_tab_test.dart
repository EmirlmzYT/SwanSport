import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';
import 'package:swansport_console/features/athletes/athlete_teams_tab.dart';

void main() {
  test('lisans engelini anlaşılır açıklar', () {
    expect(
      teamMembershipErrorMessage(
          StateError('Hesapsız sporcu için branş lisans kaydı gerekli')),
      contains('geçerli branş lisansı'),
    );
  });

  testWidgets('kulüp yöneticisi sporcuya takım ekler ve çıkarır',
      (tester) async {
    var member = false;
    var addCalls = 0;
    var removeCalls = 0;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        activeClubProvider.overrideWith((_) async =>
            const ClubRef(id: 'club-1', name: 'Kulüp', role: 'club_admin')),
        teamsProvider.overrideWith(
            (_) async => const [TeamRow(id: 'team-1', name: 'A Takım')]),
        clubTrainingStatusProvider(('athlete-1', 'team-1')).overrideWith(
          (_) async => const ClubTrainingStatus(
            sportCode: 'futbol',
            licenseStatus: 'none',
            guardianRequired: false,
            guardianLinked: true,
            clubRegistrationActive: true,
            membershipKind: 'academy',
          ),
        ),
        teamRosterProvider('team-1').overrideWith((_) async => member
            ? const [
                (
                  id: 'membership-1',
                  athleteId: 'athlete-1',
                  name: 'Ada',
                  jersey: null
                )
              ]
            : const []),
        teamRosterAddCommandProvider
            .overrideWithValue((teamId, athleteId) async {
          expect(teamId, 'team-1');
          expect(athleteId, 'athlete-1');
          addCalls++;
          member = true;
        }),
        teamRosterRemoveCommandProvider.overrideWithValue((membershipId) async {
          expect(membershipId, 'membership-1');
          removeCalls++;
          member = false;
        }),
      ],
      child: const MaterialApp(
        home: Scaffold(body: AthleteTeamsTab(athleteId: 'athlete-1')),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Üye değil'), findsOneWidget);
    await tester.tap(find.text('Takıma ekle'));
    await tester.pumpAndSettle();
    expect(addCalls, 1);
    expect(find.textContaining('Takım üyesi'), findsOneWidget);
    await tester.tap(find.text('Çıkar'));
    await tester.pumpAndSettle();
    expect(removeCalls, 1);
    expect(find.textContaining('Üye değil'), findsOneWidget);
  });
}
