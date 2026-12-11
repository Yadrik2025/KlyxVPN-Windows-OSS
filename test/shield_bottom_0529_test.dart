import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/klyx_shield_card.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('bottom Shield control delegates opt-in: $brightness', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final calls = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: Scaffold(
            body: KlyxShieldCard(
              compact: true,
              standaloneStatus: 'Without VPN: system filtering not active',
              onPreferenceChanged: (value) async => calls.add(value),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final toggle = find.byKey(const ValueKey('klyx_shield_request'));
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(calls, [true]);
      expect(
        find.text('Without VPN: system filtering not active'),
        findsOneWidget,
      );
      expect(find.text('Active without VPN'), findsNothing);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(calls, [true, false]);
    });
  }
  test('one Shield control and no disconnected DNS activation', () {
    final source = File('lib/main.dart').readAsStringSync();
    expect(RegExp(r'KlyxShieldCard\(').allMatches(source).length, 1);
    final settings = source
        .split('Widget fSettings()')
        .last
        .split('Widget fAboutInfo')
        .first;
    expect(settings, isNot(contains('standalone_shield_test')));
    final diagnostics = source
        .split('Widget fSettingsDiagnostics()')
        .last
        .split('Widget fSettingsActions()')
        .first;
    expect(diagnostics, isNot(contains('standalone_shield_test')));
    expect(source, isNot(contains('issuePrivateDns')));
    expect(source, contains('recoverLegacyShieldDns'));
  });
}
