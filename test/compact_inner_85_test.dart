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

  for (final viewport in const <Size>[
    Size(760, 540),
    Size(1050, 650),
    Size(1280, 720),
  ]) {
    testWidgets(
      'Inner pages are compact at ${viewport.width}x${viewport.height}',
      (tester) async {
        await tester.binding.setSurfaceSize(viewport);
        addTearDown(() async => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(const KlyxWindowsApp());
        await tester.pump();
        // The home screen remains the user's already-approved size.
        expect(
          find.byKey(const ValueKey('klyx-inner-85-percent')),
          findsNothing,
        );
        for (final page in const [6, 2, 5, 3, 4, 1]) {
          final nav = find.byKey(ValueKey<String>('pastel-menu-$page'));
          await tester.ensureVisible(nav);
          await tester.tap(nav);
          await tester.pump();
          final mq = tester.widget<MediaQuery>(
            find.byKey(const ValueKey('klyx-inner-85-percent')),
          );
          expect(mq.data.textScaler.scale(20), closeTo(17, 0.01));
          expect(
            tester.takeException(),
            isNull,
            reason: 'Inner page $page must fit in $viewport',
          );
        }
      },
    );
  }
}
