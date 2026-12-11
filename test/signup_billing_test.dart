// ignore_for_file: deprecated_member_use
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';
import 'package:klyxvpn_windows/tariffs_page.dart';
import 'package:klyxvpn_windows/registration_dialog.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'Email signup uses server-generated client login and saves no password',
    () async {
      final messages = <String>[];
      final client = MockClient((request) async {
        messages.add('${request.method} ${request.url.path}');
        if (request.url.path == '/v1/auth/register') {
          final body = jsonDecode(request.body) as Map;
          expect(body['email'], 'new@example.org');
          expect(body['password'], 'a-safe-long-password-123');
          expect(request.headers['Authorization'], isNull);
          return http.Response(
            jsonEncode({
              'access_token': 'fake-local-test-token',
              'client_id': 'KLYX-ABCDEF123456',
              'email': 'new@example.org',
              'subscription_required': true,
            }),
            201,
          );
        }
        if (request.url.path == '/v1/me') {
          expect(
            request.headers['Authorization'],
            'Bearer fake-local-test-token',
          );
          return http.Response(
            jsonEncode({
              'client_id': 'KLYX-ABCDEF123456',
              'email': 'new@example.org',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });
      final api = KlyxApi(client: client);
      try {
        final assigned = await api.registerEmail(
          email: 'new@example.org',
          password: 'a-safe-long-password-123',
        );
        expect(assigned, 'KLYX-ABCDEF123456');
        expect(await api.hasSession, true);
        expect(await api.storedCustomerId, assigned);
        expect((await api.me())['client_id'], assigned);
        expect(messages, ['POST /v1/auth/register', 'GET /v1/me']);
      } finally {
        api.dispose();
      }
    },
  );

  test(
    'Tariff API fetches live prices, creates only an UNPAID invoice',
    () async {
      var invoiceSeen = false;
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/v1/billing/plans':
            return http.Response(
              jsonEncode([
                {
                  'id': 'test-plan-id',
                  'title': 'Standard',
                  'price_minor': 19900,
                  'currency': 'UAH',
                  'duration_days': 30,
                  'device_limit': 3,
                  'download_mbps': 40,
                  'upload_mbps': 20,
                  'speed_limit_enabled': true,
                },
              ]),
              200,
            );
          case '/v1/billing/me':
            return http.Response(
              '{"subscription":{"active":false,"status":"none"}}',
              200,
            );
          case '/v1/billing/invoices':
            if (request.method == 'GET') {
              return http.Response('[]', 200);
            }
            invoiceSeen = true;
            expect(request.headers['Idempotency-Key'], isNotEmpty);
            expect(jsonDecode(request.body)['plan_id'], 'test-plan-id');
            return http.Response(
              '{"id":"invoice-test-id","status":"pending","checkout_available":false,"payment_url":null}',
              201,
            );
        }
        return http.Response('{}', 404);
      });
      FlutterSecureStorage.setMockInitialValues({
        KlyxApi.tokenKey: 'test-local-token',
      });
      final api = KlyxApi(client: client);
      try {
        final plans = await api.plans();
        expect(plans.single['price_minor'], 19900);
        expect(plans.single['download_mbps'], 40);
        expect((await api.billingMe())['subscription']['active'], false);
        final invoice = await api.createInvoice('test-plan-id');
        expect(invoice['status'], 'pending');
        expect(invoice['checkout_available'], false);
        expect(invoiceSeen, true);
      } finally {
        api.dispose();
      }
    },
  );

  test('Free month activation sends no payment or invoice', () async {
    FlutterSecureStorage.setMockInitialValues({
      KlyxApi.tokenKey: 'test-local-token',
    });
    var freeCalls = 0;
    var invoiceCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/activate-free')) {
        freeCalls++;
        expect(request.method, 'POST');
        expect(
          request.url.path,
          '/v1/billing/plans/free-plan-id/activate-free',
        );
        expect(request.headers['Authorization'], 'Bearer test-local-token');
        return http.Response(
          '{"status":"active","active":true,'
          '"plan":{"id":"free-plan-id","title":"Free 30 days"},'
          '"expires_at":"2026-12-27T00:00:00+00:00"}',
          200,
        );
      }
      if (request.url.path == '/v1/billing/invoices') invoiceCalls++;
      return http.Response('{}', 404);
    });
    final api = KlyxApi(client: client);
    try {
      final response = await api.activateFreePlan('free-plan-id');
      expect(response['active'], true);
      expect(freeCalls, 1);
      expect(invoiceCalls, 0);
    } finally {
      api.dispose();
    }
  });

  testWidgets('Zero-price tariff is shown as free and can be activated', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: const [Locale('uk'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: TariffsPage(
            plans: const [
              {
                'id': 'free-plan-id',
                'title': '1 місяць безкоштовно',
                'price_minor': 0,
                'currency': 'UAH',
                'duration_days': 30,
                'device_limit': 3,
                'speed_limit_enabled': false,
              },
            ],
            loggedIn: true,
            loading: false,
            processing: false,
            onRefresh: () {},
            onSelect: (id) async {
              selected = id;
            },
            onRegister: () {},
          ),
        ),
      ),
    );
    expect(find.text('0 грн'), findsOneWidget);
    expect(find.text('Активувати безкоштовно'), findsOneWidget);
    await tester.tap(find.text('Активувати безкоштовно'));
    await tester.pump();
    expect(selected, 'free-plan-id');
  });

  testWidgets('Tariff cards render price, limits and selection', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: const [Locale('uk'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: TariffsPage(
            plans: const [
              {
                'id': 'test-plan-id',
                'title': 'Standard',
                'price_minor': 19900,
                'currency': 'UAH',
                'duration_days': 30,
                'device_limit': 3,
                'download_mbps': 40,
                'upload_mbps': 20,
                'speed_limit_enabled': true,
              },
            ],
            loggedIn: true,
            loading: false,
            processing: false,
            onRefresh: () {},
            onSelect: (value) async => selected = value,
            onRegister: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('199.00 ₴'), findsOneWidget);
    expect(find.textContaining('40 / ↑ 20'), findsOneWidget);
    await tester.tap(find.text('Перейти до оплати'));
    await tester.pump();
    expect(selected, 'test-plan-id');
  });

  testWidgets('Sign-up checks email, password length and confirmation', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    final result = <RegistrationCredentials?>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: const [Locale('uk'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () async =>
                  result.add(await showKlyxRegistrationDialog(context)),
              child: const Text('Open registration'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open registration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Введи коректну електронну пошту'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'new@example.org');
    await tester.enterText(fields.at(1), 'a-safe-long-password-123');
    await tester.enterText(fields.at(2), 'different-password-456');
    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Паролі не збігаються'), findsOneWidget);

    await tester.enterText(fields.at(2), 'a-safe-long-password-123');
    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();
    expect(result.single?.email, 'new@example.org');
    expect(result.single?.password, 'a-safe-long-password-123');
  });
}
