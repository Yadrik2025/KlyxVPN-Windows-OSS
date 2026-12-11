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

class _OfflineTestVpn extends WindowsWireGuard {
  @override
  Future<bool> isConnected() async => false;
  @override
  Future<void> checkInstalled() async {}
  @override
  Future<void> checkAdministrator() async {}
}

void main() {
  testWidgets('650x450 locations search and unavailable Premium lock', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      KlyxApi.tokenKey: 'test-token-not-real',
    });
    LanguageSettings.selected.value = 'uk';
    final client = MockClient((request) async {
      if (request.url.path == '/v1/nodes') {
        expect(request.headers['Authorization'], 'Bearer test-token-not-real');
        return http.Response(
          jsonEncode([
            {
              'id': 'node-1',
              'country': 'Poland',
              'country_code': 'PL',
              'city': 'Warsaw',
              'port': 33434,
            },
            {
              'id': 'node-aabbccddeeff0011',
              'country': 'Germany',
              'country_code': 'DE',
              'city': 'Berlin',
              'tier': 'premium',
              'available_for_account': false,
              'port': 33434,
            },
          ]),
          200,
        );
      }
      return http.Response('{"detail":"not found"}', 404);
    });
    final api = KlyxApi(client: client);
    await tester.binding.setSurfaceSize(const Size(650, 450));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
      api.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        home: KlyxHome(api: api, vpn: _OfflineTestVpn()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final locations = find.byKey(const ValueKey('pastel-menu-1'));
    expect(locations, findsOneWidget);
    await tester.tap(locations);
    await tester.pump();
    expect(find.byKey(const ValueKey('locations-search')), findsOneWidget);
    expect(find.textContaining('Premium'), findsWidgets);
    expect(find.byKey(const ValueKey('country-flag-DE')), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const ValueKey('locations-search')),
      'Warsaw',
    );
    await tester.pump();
    expect(find.textContaining('Warsaw'), findsWidgets);
    expect(find.textContaining('Berlin'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
