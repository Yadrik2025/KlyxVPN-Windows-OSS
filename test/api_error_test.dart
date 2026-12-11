import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';

void main() {
  test('shows the rejected field for FastAPI 422 responses', () {
    final body = jsonEncode({
      'detail': [
        {
          'type': 'missing',
          'loc': ['body', 'identifier'],
          'input': {},
        },
        {
          'type': 'string_too_short',
          'loc': ['body', 'password'],
          'ctx': {'min_length': 12},
          'input': 'secret-should-not-be-shown',
        },
      ],
    });
    final message = KlyxApi.errorMessage(422, body);
    expect(message, contains('ідентифікатор інсталяції'));
    expect(message, contains('пароль: мінімум 12 символів'));
    expect(message, isNot(contains('secret-should-not-be-shown')));
  });

  test('does not echo raw server errors or secrets', () {
    expect(
      KlyxApi.errorMessage(422, 'invalid json'),
      'API повернув помилку 422.',
    );
    expect(
      KlyxApi.errorMessage(500, '{"detail":"sensitive-data"}'),
      'API повернув помилку 500.',
    );
  });
}
