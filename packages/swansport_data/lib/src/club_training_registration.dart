import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_scope.dart';

/// Club training eligibility and official competition licensing are distinct.
class ClubTrainingStatus {
  const ClubTrainingStatus({
    required this.sportCode,
    required this.licenseStatus,
    required this.guardianRequired,
    required this.guardianLinked,
    required this.clubRegistrationActive,
    this.membershipKind,
    this.clubValidUntil,
    this.licenseExpiresOn,
  });

  final String sportCode;
  final String? membershipKind;
  final DateTime? clubValidUntil;
  final bool clubRegistrationActive;
  final String licenseStatus;
  final DateTime? licenseExpiresOn;
  final bool guardianRequired;
  final bool guardianLinked;

  bool get canJoinTrainingTeam =>
      guardianLinked && (clubRegistrationActive || licenseStatus == 'licensed');

  factory ClubTrainingStatus.fromMap(Map<String, dynamic> row) =>
      ClubTrainingStatus(
        sportCode: row['sport_code'] as String,
        membershipKind: row['membership_kind'] as String?,
        clubValidUntil: DateTime.tryParse('${row['club_valid_until'] ?? ''}'),
        clubRegistrationActive: row['club_registration_active'] == true,
        licenseStatus: row['license_status'] as String? ?? 'none',
        licenseExpiresOn:
            DateTime.tryParse('${row['license_expires_on'] ?? ''}'),
        guardianRequired: row['guardian_required'] == true,
        guardianLinked: row['guardian_linked'] == true,
      );
}

class ClubTrainingRegistrationService {
  const ClubTrainingRegistrationService(this._client);

  final SupabaseClient _client;

  /// Reads the active club enrollment and independent federation license state.
  Future<ClubTrainingStatus> status(String athleteId, String teamId) async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'club_athlete_training_status',
      params: {'p_athlete': athleteId, 'p_team': teamId},
    );
    return ClubTrainingStatus.fromMap(row);
  }

  /// Saves a trial or academy enrollment without manufacturing a license.
  Future<void> register({
    required String athleteId,
    required String clubId,
    required String sportCode,
    required String membershipKind,
    DateTime? validUntil,
  }) async {
    if (membershipKind != 'trial' && membershipKind != 'academy') {
      throw ArgumentError.value(membershipKind, 'membershipKind');
    }
    if (membershipKind == 'trial' && validUntil == null) {
      throw ArgumentError('Deneme üyeliği için bitiş tarihi gerekli.');
    }
    await _client.from('club_training_registrations').upsert(
      {
        'athlete_id': athleteId,
        'club_id': clubId,
        'sport_code': sportCode,
        'membership_kind': membershipKind,
        'valid_until': validUntil?.toIso8601String().substring(0, 10),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'athlete_id,sport_code',
    );
  }
}

final clubTrainingRegistrationServiceProvider =
    Provider<ClubTrainingRegistrationService>((ref) {
  return ClubTrainingRegistrationService(ref.watch(supabaseClientProvider));
});

typedef ClubTrainingRegisterCommand = Future<void> Function({
  required String athleteId,
  required String clubId,
  required String sportCode,
  required String membershipKind,
  DateTime? validUntil,
});

final clubTrainingRegisterCommandProvider =
    Provider<ClubTrainingRegisterCommand>((ref) {
  return ref.watch(clubTrainingRegistrationServiceProvider).register;
});

final clubTrainingStatusProvider = FutureProvider.autoDispose
    .family<ClubTrainingStatus, (String athleteId, String teamId)>(
        (ref, key) async {
  if (!ref.watch(isSupabaseEnabledProvider)) {
    throw StateError('Kulüp üyeliği servisi kullanılamıyor.');
  }
  return ref
      .watch(clubTrainingRegistrationServiceProvider)
      .status(key.$1, key.$2);
});
