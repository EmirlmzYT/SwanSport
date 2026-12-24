import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_data/swansport_data.dart';

void main() {
  test('akademi kaydı ve veli bağı takım antrenmanına izin verir', () {
    final status = ClubTrainingStatus.fromMap(const {
      'sport_code': 'futbol',
      'membership_kind': 'academy',
      'club_registration_active': true,
      'license_status': 'none',
      'guardian_required': true,
      'guardian_linked': true,
    });
    expect(status.canJoinTrainingTeam, isTrue);
    expect(status.licenseStatus, 'none');
  });

  test('velisi bağlanmamış veya süresi dolmuş üye takıma alınmaz', () {
    final noGuardian = ClubTrainingStatus.fromMap(const {
      'sport_code': 'futbol',
      'club_registration_active': true,
      'license_status': 'none',
      'guardian_required': true,
      'guardian_linked': false,
    });
    final expiredTrial = ClubTrainingStatus.fromMap(const {
      'sport_code': 'futbol',
      'membership_kind': 'trial',
      'club_registration_active': false,
      'license_status': 'none',
      'guardian_required': false,
      'guardian_linked': true,
    });
    expect(noGuardian.canJoinTrainingTeam, isFalse);
    expect(expiredTrial.canJoinTrainingTeam, isFalse);
  });
}
