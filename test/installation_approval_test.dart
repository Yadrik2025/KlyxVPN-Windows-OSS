import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test(
    '423 awaiting approval preserves installation profile across retries',
    () async {
      final requests = <String>[];
      var attempt = 0;
      final client = MockClient((request) async {
        expect(request.url.path, '/v1/auth/installation');
        expect(request.method, 'POST');
        requests.add(request.body);
        attempt++;
        return attempt == 1
            ? http.Response(
                jsonEncode({'detail': 'Account awaiting approval or disabled'}),
                423,
              )
            : http.Response(
                jsonEncode({
                  'access_token': 'test-session',
                  'token_type': 'bearer',
                }),
                200,
              );
      });
      const storage = FlutterSecureStorage();
      final api = KlyxApi(client: client, storage: storage);
      try {
        await expectLater(
          api.signInInstallation(),
          throwsA(
            isA<KlyxApiError>()
                .having((e) => e.status, 'status', 423)
                .having(
                  (e) => e.message,
                  'description',
                  contains('очікує схвалення'),
                ),
          ),
        );
        final before = await storage.read(key: KlyxApi.accountKey);
        expect(before, isNotNull);
        expect(await api.installationLookupCode, isNotNull);
        expect((await api.installationLookupCode)!.length, 8);
        expect(await api.hasSession, false);

        // After a billing administrator approves the same account,
        // retrying must use the SAME installation credentials.
        await api.signInInstallation();
        final after = await storage.read(key: KlyxApi.accountKey);
        expect(after, before);
        expect(requests, hasLength(2));
        expect(requests.first, requests.last);
        expect(await api.hasSession, true);
      } finally {
        api.dispose();
      }
    },
  );

  test(
    '423 from node loading does not look like a failed registration',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        KlyxApi.tokenKey: 'test-session',
      });
      final client = MockClient(
        (request) async => http.Response(
          '{"detail":"Account awaiting approval or disabled"}',
          423,
        ),
      );
      final api = KlyxApi(client: client);
      try {
        await expectLater(
          api.nodes(),
          throwsA(
            isA<KlyxApiError>()
                .having((e) => e.status, 'status', 423)
                .having((e) => e.message, 'description', contains('обмежений')),
          ),
        );
      } finally {
        api.dispose();
      }
    },
  );
}
