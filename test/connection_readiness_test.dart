// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';

void main() {
  test('blocked account errors are localized without bypassing the lock', () {
    expect(
      LanguageSettings.translate(
        const Locale('ru'),
        'Акаунт заблоковано адміністратором.',
      ),
      'Аккаунт заблокирован администратором.',
    );
    expect(
      LanguageSettings.translate(
        const Locale('en'),
        'Акаунт заблоковано адміністратором.',
      ),
      'Account blocked by an administrator.',
    );
  });

  test('admin rights detection checks high integrity instead of localized group names', () {
    expect(WindowsWireGuard.hasElevatedToken('S-1-16-8192'), isFalse);
    expect(
      WindowsWireGuard.hasElevatedToken('High Mandatory Level S-1-16-12288'),
      isTrue,
    );
    expect(WindowsWireGuard.hasElevatedToken('S-1-16-16384'), isTrue);
    expect(WindowsWireGuard.hasElevatedToken('S-1-16-122880'), isFalse);
  });

  testWidgets(
    'administrator restart asks permission and permits cancellation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      LanguageSettings.selected.value = 'uk';
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      await tester.tap(find.text('Налаштування').first);
      await tester.pump();
      expect(find.text('Запустити від адміністратора'), findsOneWidget);
      await tester.tap(find.text('Запустити від адміністратора'));
      await tester.pump();
      expect(find.text('Запустити від адміністратора?'), findsOneWidget);
      await tester.tap(find.text('Скасувати'));
      await tester.pump();
      expect(find.text('Запустити від адміністратора?'), findsNothing);
    },
  );
}
