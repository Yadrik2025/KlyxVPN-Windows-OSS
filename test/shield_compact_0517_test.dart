// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/klyx_shield_card.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Compact Shield toggle in ${brightness.name} theme', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        KlyxShieldCard.preferenceKey: true,
      });
      await tester.binding.setSurfaceSize(const Size(650, 450));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: const Scaffold(
            body: KlyxShieldCard(compact: true, sessionUsesShieldDns: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final toggle = find.byKey(const ValueKey('klyx_shield_request'));
      expect(toggle, findsOneWidget);
      expect(find.text('Klyx Shield'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      expect(tester.getSize(toggle).height, lessThan(110));
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      expect(
        (await SharedPreferences.getInstance()).getBool(
          KlyxShieldCard.preferenceKey,
        ),
        isFalse,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
