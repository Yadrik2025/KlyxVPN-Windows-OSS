import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'Restart survives expired JWT and securely rotates refresh token',
    () async {
      final calls = <String>[];
      final client = MockClient((req) async {
        calls.add('${req.method} ${req.url.path}');
        if (req.url.path == '/v1/auth/login') {
          return http.Response(
            jsonEncode({
              'access_token': 'expired-12-hour-token',
              'refresh_token': 'refresh-token-a',
              'client_id': 'KLYX-ABCDEF123456',
            }),
            200,
          );
        }
        if (req.url.path == '/v1/auth/refresh') {
          expect(jsonDecode(req.body)['refresh_token'], 'refresh-token-a');
          expect(req.headers['Authorization'], isNull);
          return http.Response(
            jsonEncode({
              'access_token': 'renewed-access-token',
              'refresh_token': 'refresh-token-b',
            }),
            200,
          );
        }
        if (req.url.path == '/v1/me') {
          if (req.headers['Authorization'] == 'Bearer expired-12-hour-token') {
            return http.Response('{"detail":"Invalid credentials"}', 401);
          }
          expect(req.headers['Authorization'], 'Bearer renewed-access-token');
          return http.Response('{"client_id":"KLYX-ABCDEF123456"}', 200);
        }
        return http.Response('{}', 404);
      });
      final firstLaunch = KlyxApi(client: client);
      await firstLaunch.signIn(
        email: 'user@example.invalid',
        password: 'no-storage-of-this-password',
      );
      expect(await firstLaunch.hasSession, true);
      // Constructing another API is equivalent to reopening Windows app.
      final secondLaunch = KlyxApi(client: client);
      expect(await secondLaunch.hasSession, true);
      expect((await secondLaunch.me())['client_id'], 'KLYX-ABCDEF123456');
      expect(calls, [
        'POST /v1/auth/login',
        'GET /v1/me',
        'POST /v1/auth/refresh',
        'GET /v1/me',
      ]);
      final stored = const FlutterSecureStorage();
      expect(await stored.read(key: KlyxApi.refreshKey), 'refresh-token-b');
      expect(await stored.read(key: KlyxApi.tokenKey), 'renewed-access-token');
      firstLaunch.dispose();
    },
  );

  test(
    'Logout revokes refresh token and next launch stays signed out',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        KlyxApi.tokenKey: 'live-access',
        KlyxApi.refreshKey: 'live-refresh',
      });
      final calls = <String>[];
      final client = MockClient((req) async {
        calls.add(req.url.path);
        if (req.url.path == '/v1/auth/logout') {
          expect(jsonDecode(req.body)['refresh_token'], 'live-refresh');
          return http.Response('', 204);
        }
        return http.Response('{}', 404);
      });
      final api = KlyxApi(client: client);
      await api.logout();
      expect(await api.hasSession, false);
      expect(calls, ['/v1/auth/logout']);
      api.dispose();
    },
  );

  test('Offline refresh does not erase the existing session', () async {
    FlutterSecureStorage.setMockInitialValues({
      KlyxApi.tokenKey: 'expired-access',
      KlyxApi.refreshKey: 'offline-refresh',
    });
    final client = MockClient((req) async {
      if (req.url.path == '/v1/me') {
        return http.Response('{"detail":"Invalid credentials"}', 401);
      }
      if (req.url.path == '/v1/auth/refresh') {
        return http.Response('{"detail":"Offline"}', 503);
      }
      return http.Response('{}', 404);
    });
    final api = KlyxApi(client: client);
    await expectLater(api.me(), throwsA(isA<KlyxApiError>()));
    expect(await api.hasSession, true);
    expect(
      await const FlutterSecureStorage().read(key: KlyxApi.refreshKey),
      'offline-refresh',
    );
    api.dispose();
  });

  test('Invalidated refresh session logs user out safely', () async {
    FlutterSecureStorage.setMockInitialValues({
      KlyxApi.tokenKey: 'old-access',
      KlyxApi.refreshKey: 'revoked-refresh',
    });
    final client = MockClient((req) async {
      if (req.url.path == '/v1/auth/refresh') {
        return http.Response('{"detail":"Invalid credentials"}', 401);
      }
      return http.Response('{"detail":"Invalid credentials"}', 401);
    });
    final api = KlyxApi(client: client);
    await expectLater(api.me(), throwsA(isA<KlyxApiError>()));
    expect(await api.hasSession, false);
    api.dispose();
  });
}
