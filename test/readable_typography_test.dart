// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageSettings.selected.value = 'uk';
  });
  testWidgets('Manrope remains readable across pastel desktop pages', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    final theme = Theme.of(tester.element(find.byType(KlyxHome)));
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Manrope');
    for (final page in [0, 1, 6, 2, 5, 3, 4]) {
      final nav = find.byKey(ValueKey<String>('pastel-menu-$page'));
      await tester.ensureVisible(nav);
      await tester.tap(nav);
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });
  for (final lang in const ['uk', 'ru', 'en', 'pl', 'nl']) {
    testWidgets('Settings navigation fits within sidebar width in $lang', (
      tester,
    ) async {
      LanguageSettings.selected.value = lang;
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      final nav = find.byKey(const ValueKey<String>('pastel-menu-3'));
      expect(nav, findsOneWidget);
      final rect = tester.getRect(nav);
      expect(rect.width, lessThanOrEqualTo(260));
      expect(rect.height, lessThan(105));
      await tester.tap(nav);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
