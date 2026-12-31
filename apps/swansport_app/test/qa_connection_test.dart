import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_app/features/qa/qa_connection.dart';

void main() {
  test('QA gateway accepts private IPv4 and rejects external targets', () {
    expect(qaGateway('http://192.168.1.20:59421')?.port, 59421);
    expect(qaGateway('http://10.2.3.4:59421/'), isNotNull);
    expect(qaGateway('http://172.16.0.2:59421'), isNotNull);
    for (final url in [
      'http://127.0.0.1:59421',
      'https://example.com:59421',
      'http://192.168.1.20:5432',
      'http://192.168.1.20:59421/?redirect=x',
      'http://user@192.168.1.20:59421',
      'http://192.168.1.20.evil.test:59421',
    ]) {
      expect(qaGateway(url), isNull, reason: url);
    }
  });

  test('only public client keys are accepted', () {
    String jwt(String role) =>
        'header.${base64Url.encode(utf8.encode(jsonEncode({'role': role})))}.signature';
    expect(isQaClientKey(jwt('anon')), isTrue);
    expect(isQaClientKey(jwt('service_role')), isFalse);
    expect(isQaClientKey('sb_secret_private'), isFalse);
    expect(isQaClientKey('not-a-key'), isFalse);
  });

  test('sessions are isolated by gateway origin', () {
    expect(QaSessionStorage('http://192.168.1.20:59421').key,
        isNot(QaSessionStorage('http://192.168.1.21:59421').key));
  });
}
