// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/app_l10n.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageSettings.selected.value = 'uk';
  });

  testWidgets(
    'Compact 650x620 window keeps VPN controls and navigation usable',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(650, 620));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      expect(find.byKey(const ValueKey('pastel-compact-rail')), findsOneWidget);
      expect(find.byKey(const ValueKey('pastel-connect')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('pastel-server-picker')),
        findsOneWidget,
      );
      for (final page in const [1, 6, 2, 5, 3, 4, 0]) {
        final nav = find.byKey(ValueKey<String>('pastel-menu-$page'));
        expect(nav, findsOneWidget);
        await tester.ensureVisible(nav);
        await tester.tap(nav);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'Page $page at 650x620');
      }
    },
  );
}
