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
  for (final size in const [Size(650, 450), Size(650, 620)]) {
    testWidgets(
      'Inline navigation fits $size and never overlays VPN controls',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() async => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(const KlyxWindowsApp());
        await tester.pump();
        final rail = find.byKey(const ValueKey('pastel-compact-rail'));
        final menu = find.byKey(const ValueKey('pastel-compact-dropdown'));
        expect(rail, findsOneWidget);
        expect(menu, findsOneWidget);
        expect(find.byType(PopupMenuItem<int>), findsNothing);
        expect(find.byKey(const ValueKey('pastel-connect')), findsOneWidget);
        expect(tester.getSize(rail).width, closeTo(61.2, 0.2));

        await tester.tap(menu);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.getSize(rail).width, closeTo(148, 0.2));
        expect(find.byType(PopupMenuItem<int>), findsNothing);
        expect(find.text('Налаштування'), findsWidgets);
        expect(tester.takeException(), isNull);

        final settings = find.byKey(const ValueKey('pastel-menu-3'));
        await tester.ensureVisible(settings);
        await tester.tap(settings);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.getSize(rail).width, closeTo(148, 0.2));
        expect(
          find.byKey(const ValueKey('klyx-inner-85-percent')),
          findsWidgets,
        );
        // Navigating to another page keeps the sidebar expanded.
        final tariffs = find.byKey(const ValueKey('pastel-menu-5'));
        await tester.tap(tariffs);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.getSize(rail).width, closeTo(148, 0.2));
        // Only clicking the hamburger collapses the expanded sidebar.
        await tester.tap(menu);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.getSize(rail).width, closeTo(61.2, 0.2));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
