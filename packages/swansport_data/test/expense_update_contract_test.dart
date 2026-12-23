import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:swansport_data/swansport_data.dart';

void main() {
  test('expense update is scoped to club and rejects a missing row', () async {
    var returnsRow = false;
    final client = SupabaseClient(
      'https://example.invalid',
      'local-test-key',
      httpClient: MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/rest/v1/expenses');
        expect(request.url.queryParameters['id'], 'eq.expense');
        expect(request.url.queryParameters['club_id'], 'eq.club-a');
        expect(jsonDecode(request.body)['amount'], 150);
        return http.Response(
          returnsRow
              ? '{"id":"expense"}'
              : '{"code":"PGRST116","details":"The result contains 0 rows","hint":null,"message":"Cannot coerce the result to a single JSON object"}',
          returnsRow ? 200 : 406,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
    addTearDown(client.dispose);
    final service = ExpenseService(client);
    await expectLater(
      service.updateExpense('expense', clubId: 'club-a', amount: 150),
      throwsA(isA<Exception>()),
    );
    returnsRow = true;
    await service.updateExpense('expense', clubId: 'club-a', amount: 150);
  });
}
