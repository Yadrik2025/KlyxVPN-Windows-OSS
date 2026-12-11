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

  for (final viewport in const <Size>[
    Size(760, 540),
    Size(900, 580),
    Size(1050, 650),
    Size(1280, 720),
    Size(1550, 850),
  ]) {
    testWidgets('Responsive desktop at ${viewport.width}x${viewport.height}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(viewport);
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      final narrow = viewport.width < 980;
      expect(
        find.byKey(const ValueKey('pastel-compact-rail')),
        narrow ? findsOneWidget : findsNothing,
      );
      expect(find.byKey(const ValueKey('pastel-connect')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('pastel-server-picker')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      for (final page in const [3, 5, 4, 1, 2, 6, 0]) {
        final menu = find.byKey(ValueKey<String>('pastel-menu-$page'));
        expect(menu, findsOneWidget);
        await tester.ensureVisible(menu);
        await tester.tap(menu);
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Viewport $viewport, page $page',
        );
      }
    });
  }
}
