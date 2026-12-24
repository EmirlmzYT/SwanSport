import 'package:swansport_data/swansport_data.dart';
import 'team_membership_error.dart';

enum BulkTeamOutcome {
  added,
  alreadyMember,
  guardianNeeded,
  registrationNeeded,
  inactive,
  failed,
}

class BulkTeamResult {
  const BulkTeamResult(this.athleteId, this.outcome, this.message);

  final String athleteId;
  final BulkTeamOutcome outcome;
  final String message;

  bool get canRetry =>
      outcome != BulkTeamOutcome.added &&
      outcome != BulkTeamOutcome.alreadyMember;
}

/// Runs each athlete through the existing server eligibility and roster rules.
class BulkTeamAssignment {
  const BulkTeamAssignment({
    required this.loadStatus,
    required this.addMember,
  });

  final Future<ClubTrainingStatus> Function(String athleteId, String teamId)
      loadStatus;
  final Future<void> Function(String teamId, String athleteId) addMember;

  /// Returns a separate, retryable outcome for every selected athlete.
  Future<List<BulkTeamResult>> assign({
    required String teamId,
    required List<AthleteRow> athletes,
    required Set<String> currentMemberIds,
  }) async {
    final results = <BulkTeamResult>[];
    for (final athlete in athletes) {
      if (!athlete.isActive) {
        results.add(BulkTeamResult(
          athlete.id,
          BulkTeamOutcome.inactive,
          'Arşivdeki sporcu önce aktifleştirilmeli.',
        ));
        continue;
      }
      if (currentMemberIds.contains(athlete.id)) {
        results.add(BulkTeamResult(
          athlete.id,
          BulkTeamOutcome.alreadyMember,
          'Zaten takımda; tekrar eklenmedi.',
        ));
        continue;
      }
      try {
        final status = await loadStatus(athlete.id, teamId);
        if (!status.guardianLinked) {
          results.add(BulkTeamResult(
            athlete.id,
            BulkTeamOutcome.guardianNeeded,
            'Doğrulanmış veli bağlantısı bekleniyor.',
          ));
          continue;
        }
        if (!status.clubRegistrationActive &&
            status.licenseStatus != 'licensed') {
          results.add(BulkTeamResult(
            athlete.id,
            BulkTeamOutcome.registrationNeeded,
            '${status.sportCode} branş kaydı gerekli.',
          ));
          continue;
        }
        await addMember(teamId, athlete.id);
        currentMemberIds.add(athlete.id);
        results.add(BulkTeamResult(
          athlete.id,
          BulkTeamOutcome.added,
          'Takıma eklendi.',
        ));
      } catch (error) {
        results.add(BulkTeamResult(
          athlete.id,
          BulkTeamOutcome.failed,
          teamMembershipErrorMessage(error),
        ));
      }
    }
    return results;
  }
}
