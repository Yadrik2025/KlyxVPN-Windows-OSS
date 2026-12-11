import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/app_l10n.dart';

void main() {
  for (final language in ['uk', 'ru', 'en', 'pl', 'nl']) {
    testWidgets('Adaptive menu preserves navigation in $language', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      LanguageSettings.selected.value = language;
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(768, 540));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      final rail = find.byKey(const ValueKey('pastel-compact-rail'));
      final menu = find.byKey(const ValueKey('pastel-compact-dropdown'));
      Future<void> resize(double width) async {
        await tester.binding.setSurfaceSize(Size(width, 540));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull);
      }

      void width(double expected) =>
          expect(tester.getSize(rail).width, closeTo(expected, .2));
      width(148);
      await resize(759);
      width(61.2);
      await resize(650);
      width(61.2);
      await tester.tap(menu);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      width(148);
      await tester.tap(find.byKey(const ValueKey('pastel-menu-5')));
      await tester.pump();
      width(148);
      await resize(740);
      width(148);
      await resize(760);
      width(148);
      await tester.tap(menu);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      width(61.2);
      await resize(800);
      width(61.2);
      await resize(650);
      width(61.2);
      await resize(820);
      width(148);
      await resize(1050);
      expect(rail, findsNothing);
      await resize(768);
      width(148);
      expect(tester.takeException(), isNull);
    });
  }
}
