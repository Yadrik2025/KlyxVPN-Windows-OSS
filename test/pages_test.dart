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
  testWidgets(
    'All seven desktop pages remain reachable without Flutter exceptions',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      for (final page in [1, 6, 2, 5, 3, 4, 0]) {
        final nav = find.byKey(ValueKey<String>('pastel-menu-$page'));
        expect(nav, findsOneWidget);
        await tester.ensureVisible(nav);
        await tester.tap(nav);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'Failed on page $page');
      }
      expect(
        find.byKey(const ValueKey<String>('pastel-connect')),
        findsOneWidget,
      );
    },
  );
  testWidgets('Settings retains WireGuard and system diagnostics', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('pastel-menu-3')));
    await tester.pump();
    expect(find.textContaining('WireGuard'), findsWidgets);
    expect(find.byKey(const ValueKey('theme-selector')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
