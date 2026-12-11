// ignore_for_file: deprecated_member_use
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';

class FakeWireGuard extends WindowsWireGuard {
  @override
  Future<bool> isConnected() async => false;

  @override
  Future<void> checkInstalled() async {}

  @override
  Future<void> checkAdministrator() async {}
}

void main() {
  testWidgets('saved installation shows activation instead of new signup', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      KlyxApi.accountKey: jsonEncode({
        'identifier': 'abcdef0123456789abcdef0123456789',
        'password': 'placeholder-for-test-only',
      }),
    });
    LanguageSettings.selected.value = 'ru';
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: LanguageSettings.supported,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: KlyxHome(vpn: FakeWireGuard()),
      ),
    );
    await tester.pumpAndSettle();
    // Keep the main connection screen clean; activation stays in Account.
    expect(find.text('Профиль ожидает активации'), findsNothing);
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Профиль ожидает активации'), findsOneWidget);
    expect(find.text('Проверить активацию'), findsOneWidget);
    expect(find.text('Код профиля в биллинге:'), findsOneWidget);
    expect(find.text('23456789'), findsOneWidget);
    expect(find.text('Создать профиль'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
