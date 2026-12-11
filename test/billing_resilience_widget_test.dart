// ignore_for_file: deprecated_member_use
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';

class _MockWindowsVpn extends WindowsWireGuard {
  @override
  Future<bool> isConnected() async => false;
  @override
  Future<void> checkInstalled() async {}
  @override
  Future<void> checkAdministrator() async {}
}

void main() {
  testWidgets(
    'Public tariff catalogue remains visible when subscription APIs fail',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({
        KlyxApi.tokenKey: 'mock-auth-token',
      });
      LanguageSettings.selected.value = 'uk';
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/v1/nodes':
            return http.Response('{"detail":"subscription required"}', 402);
          case '/v1/billing/plans':
            expect(request.headers['Authorization'], isNull);
            return http.Response(
              jsonEncode([
                {
                  'id': 'free',
                  'code': 'free_30',
                  'title': 'Free',
                  'duration_days': 30,
                  'price_minor': 0,
                  'currency': 'UAH',
                  'active': 1,
                  'device_limit': 3,
                },
                {
                  'id': 'premium',
                  'code': 'premium',
                  'title': 'Premium',
                  'duration_days': 30,
                  'price_minor': 19900,
                  'currency': 'UAH',
                  'active': 1,
                  'device_limit': 5,
                },
              ]),
              200,
            );
          case '/v1/billing/me':
          case '/v1/billing/invoices':
            return http.Response('{"detail":"unavailable"}', 503);
          default:
            return http.Response('{"detail":"not found"}', 404);
        }
      });
      final api = KlyxApi(client: client);
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
        api.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: KlyxHome(api: api, vpn: _MockWindowsVpn()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Premium'), findsOneWidget);
      expect(find.text('0.00 \u20b4'), findsOneWidget);
      expect(find.text('199.00 ₴'), findsOneWidget);
    },
  );
}
