import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'Recovery requests code and changes password without account login',
    () async {
      final calls = <String>[];
      final client = MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        expect(request.headers['Authorization'], isNull);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (request.url.path == '/v1/auth/password-reset/request') {
          expect(body, {'email': 'person@example.org'});
          return http.Response(
            '{"message":"If a recovery email is registered, an access code will be sent."}',
            202,
          );
        }
        if (request.url.path == '/v1/auth/password-reset/confirm') {
          expect(body['email'], 'person@example.org');
          expect(body['code'], '12345678');
          expect(body['new_password'], 'my-new-long-password-123');
          return http.Response(
            '{"password_changed":true,"sessions_revoked":true}',
            200,
          );
        }
        return http.Response('{}', 404);
      });
      FlutterSecureStorage.setMockInitialValues({
        KlyxApi.tokenKey: 'old-session-token',
      });
      final api = KlyxApi(client: client);
      try {
        await api.requestPasswordReset('  person@example.org ');
        expect(await api.hasSession, true);
        await api.confirmPasswordReset(
          email: 'person@example.org',
          code: '12345678',
          newPassword: 'my-new-long-password-123',
        );
        expect(await api.hasSession, false);
        expect(calls, [
          'POST /v1/auth/password-reset/request',
          'POST /v1/auth/password-reset/confirm',
        ]);
      } finally {
        api.dispose();
      }
    },
  );

  test(
    'Recovery mail outage returns a safe error and does not change session',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        KlyxApi.tokenKey: 'original-session',
      });
      final api = KlyxApi(
        client: MockClient((request) async {
          expect(request.url.path, '/v1/auth/password-reset/request');
          return http.Response('{"detail":"Email delivery unavailable"}', 503);
        }),
      );
      try {
        await expectLater(
          api.requestPasswordReset('unknown@example.org'),
          throwsA(isA<KlyxApiError>().having((e) => e.status, 'status', 503)),
        );
        expect(await api.hasSession, true);
      } finally {
        api.dispose();
      }
    },
  );
}
