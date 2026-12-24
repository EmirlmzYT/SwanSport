import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_data/swansport_data.dart';

void main() {
  test('akademi kulübü resmî kulüpten ayrı okunur', () {
    final academy = ClubRef.fromClubRow(const {
      'id': 'academy-1',
      'name': 'Deneme Akademisi',
      'status': 'active',
      'club_kind': 'academy',
    });
    final official = ClubRef.fromClubRow(const {
      'id': 'official-1',
      'name': 'Resmî Kulüp',
    });
    expect(academy.kind, 'academy');
    expect(official.kind, 'official');
  });
}
