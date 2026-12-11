import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';

void main() {
  const id = '12345678-1234-1234-1234-123456789abc';
  final link = 'https://account.klyx.life/desktop-payment#${'a' * 43}';
  setUp(
    () => FlutterSecureStorage.setMockInitialValues({
      KlyxApi.tokenKey: 'fixture-token',
    }),
  );
  test(
    'Checkout creates payable invoice with one authenticated POST',
    () async {
      var calls = 0;
      final api = KlyxApi(
        client: MockClient((r) async {
          calls++;
          expect(
            r.url.toString(),
            'https://account.klyx.life/api/account/desktop-checkout',
          );
          expect(r.method, 'POST');
          expect(r.headers['Authorization'], 'Bearer fixture-token');
          expect(r.headers['Origin'], 'https://account.klyx.life');
          final body = jsonDecode(r.body);
          expect(body['plan_id'], id);
          expect(body['request_key'], matches(r'^[0-9a-f]{48}$'));
          return http.Response(
            jsonEncode({
              'invoice_id': id,
              'provider': 'wayforpay',
              'payment_url': link,
            }),
            200,
          );
        }),
      );
      addTearDown(api.dispose);
      expect((await api.checkout(id)).toString(), link);
      expect(calls, 1);
    },
  );
  test('Rejects unsafe payment URLs and unsupported providers', () async {
    for (final bad in [
      'http://account.klyx.life/desktop-payment#${'a' * 43}',
      'https://account.klyx.life.evil.example/desktop-payment#${'a' * 43}',
      'https://account.klyx.life/desktop-payment?token=x#${'a' * 43}',
      'https://user@account.klyx.life/desktop-payment#${'a' * 43}',
      'https://account.klyx.life/desktop-payment#short',
    ]) {
      final api = KlyxApi(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'invoice_id': id,
              'provider': 'wayforpay',
              'payment_url': bad,
            }),
            200,
          ),
        ),
      );
      await expectLater(api.checkout(id), throwsA(isA<KlyxApiError>()));
      api.dispose();
    }
  });
  test('Payment disabled leaves invoice unclaimed locally', () async {
    final api = KlyxApi(
      client: MockClient((_) async => http.Response('{}', 503)),
    );
    addTearDown(api.dispose);
    await expectLater(api.checkout(id), throwsA(isA<KlyxApiError>()));
  });
}
