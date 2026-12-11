import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';
import 'package:klyxvpn_windows/klyx_shield_card.dart';

class FakeVpn extends WindowsWireGuard {
  bool running = false;
  String? dns;
  @override
  Future<bool> isConnected() async => running;
  @override
  Future<bool> hasRecentHandshake() async => running;
  @override
  Future<void> checkInstalled() async {}
  @override
  Future<void> checkAdministrator() async {}
  @override
  Future<({String privateKey, String publicKey})> keys({
    required String accountId,
    required Iterable<String> registeredKeys,
  }) async => (privateKey: 'fixture-private', publicKey: 'fixture-public');
  @override
  Future<void> connect({
    required String privateKey,
    required String address,
    required String publicKey,
    required String endpoint,
    required String dns,
  }) async {
    this.dns = dns;
    running = true;
  }

  @override
  Future<({int received, int sent})?> readTransfer() async => null;
  @override
  Future<({String? ip, DateTime? started})> readTunnelDetails() async =>
      (ip: null, started: null);
}

void main() {
  for (final mode in ['ready', 'unavailable', 'missing', 'denied']) {
    testWidgets('Shield after connection: $mode', (tester) async {
      SharedPreferences.setMockInitialValues({
        KlyxShieldCard.preferenceKey: true,
      });
      FlutterSecureStorage.setMockInitialValues({
        KlyxApi.tokenKey: 'fixture-token',
      });
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      var calls = 0;
      final vpn = FakeVpn();
      final api = KlyxApi(
        client: MockClient((request) async {
          http.Response response(Object data) =>
              http.Response(jsonEncode(data), 200);
          final node = <String, dynamic>{
            'id': 'node-1',
            'country': 'Poland',
            'country_code': 'PL',
            'status': 'configured',
            'endpoint': '127.0.0.1',
            'port': 51820,
            'public_key': 'fixture-server',
            'dns': '1.1.1.1',
            'shield_allowed': true,
            'shield_ready': true,
            'shield_dns': '10.66.0.1',
          };
          switch (request.url.path) {
            case '/v1/nodes':
              calls++;
              if (calls > 1) {
                if (mode == 'unavailable') return http.Response('{}', 503);
                if (mode == 'missing') node.remove('shield_allowed');
                if (mode == 'denied') node['shield_allowed'] = false;
              }
              return response([node]);
            case '/v1/me':
              return response({'id': 'fixture-account'});
            case '/v1/devices':
              return response([
                {
                  'id': 'fixture-device',
                  'public_key': 'fixture-public',
                  'vpn_ip': '10.66.0.129',
                },
              ]);
            case '/v1/billing/me':
              return response({'shield_allowed': mode != 'denied'});
            default:
              return http.Response('{}', 404);
          }
        }),
      );
      addTearDown(api.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: KlyxHome(api: api, vpn: vpn),
        ),
      );
      await tester.pumpAndSettle();
      final card = find.byType(KlyxShieldCard);
      expect(card, findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pastel-connect')));
      await tester.pumpAndSettle();
      expect(vpn.running, true);
      expect(vpn.dns, mode == 'ready' ? '10.66.0.1' : '1.1.1.1');
      if (mode == 'denied') {
        expect(card, findsNothing);
      } else {
        expect(card, findsOneWidget);
        final widget = tester.widget<KlyxShieldCard>(card);
        expect(widget.verificationPending, mode != 'ready');
        expect(widget.sessionUsesShieldDns, mode == 'ready');
        if (mode != 'ready') {
          expect(
            tester
                .widget<SwitchListTile>(
                  find.byKey(const ValueKey('klyx_shield_request')),
                )
                .onChanged,
            isNull,
          );
          await tester.pump(const Duration(seconds: 8));
          await tester.pumpAndSettle();
          expect(card, findsOneWidget);
          expect(
            tester.widget<KlyxShieldCard>(card).verificationPending,
            false,
          );
        }
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
