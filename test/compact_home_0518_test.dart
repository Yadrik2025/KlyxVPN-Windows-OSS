// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/klyx_shield_card.dart';

void main() {
  for (final language in ['uk', 'ru', 'en']) {
    testWidgets('Unauthenticated home hides Shield in $language', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        KlyxShieldCard.preferenceKey: true,
      });
      LanguageSettings.selected.value = language;
      await tester.binding.setSurfaceSize(const Size(634, 525));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final shield = find.byKey(const ValueKey('klyx_shield_card'));
      expect(shield, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
