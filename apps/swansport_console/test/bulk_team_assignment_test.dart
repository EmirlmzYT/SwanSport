import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_console/features/athletes/bulk_team_assignment.dart';
import 'package:swansport_data/swansport_data.dart';

void main() {
  test('bulk assignment checks every athlete and retries only eligible rows',
      () async {
    final added = <String>[];
    var guardianReady = false;
    final runner = BulkTeamAssignment(
      loadStatus: (athleteId, _) async => ClubTrainingStatus(
        sportCode: 'football',
        licenseStatus: 'none',
        guardianRequired: athleteId == 'guardian',
        guardianLinked: athleteId != 'guardian' || guardianReady,
        clubRegistrationActive: athleteId != 'registration',
      ),
      addMember: (_, athleteId) async => added.add(athleteId),
    );
    const athletes = [
      AthleteRow(id: 'ready', firstName: 'A', lastName: 'A'),
      AthleteRow(id: 'guardian', firstName: 'B', lastName: 'B'),
      AthleteRow(id: 'registration', firstName: 'C', lastName: 'C'),
      AthleteRow(
          id: 'inactive', firstName: 'D', lastName: 'D', status: 'inactive'),
    ];
    final members = <String>{};
    final first = await runner.assign(
      teamId: 'team',
      athletes: athletes,
      currentMemberIds: members,
    );
    expect(first.map((r) => r.outcome), [
      BulkTeamOutcome.added,
      BulkTeamOutcome.guardianNeeded,
      BulkTeamOutcome.registrationNeeded,
      BulkTeamOutcome.inactive,
    ]);
    expect(added, ['ready']);
    guardianReady = true;
    final second = await runner.assign(
      teamId: 'team',
      athletes: athletes,
      currentMemberIds: members,
    );
    expect(second.first.outcome, BulkTeamOutcome.alreadyMember);
    expect(second[1].outcome, BulkTeamOutcome.added);
    expect(added, ['ready', 'guardian']);
  });
}
