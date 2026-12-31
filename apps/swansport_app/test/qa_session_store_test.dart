import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_app/features/qa/qa_session_store.dart';

String session(String id) => jsonEncode({
      'user': {'id': id},
      'access_token': 'test-$id',
      'refresh_token': 'refresh-$id',
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('stores separate users and blocks stale writes during 20 switches',
      () async {
    final store = QaSessionStorage('http://192.168.1.2:59421');
    await store.activate(session('a'));
    await store.activate(session('b'));
    for (var i = 0; i < 20; i++) {
      final next = i.isEven ? 'a' : 'b';
      final previous = i.isEven ? 'b' : 'a';
      store.blockOldWrites(next);
      await store.persistSession(session(previous));
      await store.activate(session(next));
      expect(await store.activeUser(), next);
      expect(await store.accessToken(), session(next));
    }
    expect(await store.users(), unorderedEquals(['a', 'b']));
    expect(await store.sessionFor('a'), session('a'));
  });

  test('restores legacy sessions and isolates gateway origins', () async {
    final a = QaSessionStorage('http://192.168.1.2:59421');
    const vault = FlutterSecureStorage();
    await vault.write(key: a.key, value: session('a'));
    await a.initialize();
    final reopened = QaSessionStorage('http://192.168.1.2:59421');
    await reopened.initialize();
    expect(await reopened.activeUser(), 'a');
    expect(await vault.read(key: a.key), isNull);
    final b = QaSessionStorage('http://192.168.1.3:59421');
    expect(await b.accessToken(), isNull);
    await reopened.removeUser('a');
    expect(await reopened.users(), isEmpty);
    expect(await reopened.accessToken(), isNull);
  });
}
