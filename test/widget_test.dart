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
  testWidgets('Desktop status and live speed cards render at 1550x850', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1550, 850));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    expect(
      find.byKey(const ValueKey<String>('pastel-connect')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('pastel-server-picker')),
      findsOneWidget,
    );
    expect(find.text('Завантаження'), findsOneWidget);
    expect(find.text('Відвантаження'), findsOneWidget);
    expect(find.text('Не підключено'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Home remains scrollable and navigable at 1280x720', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    expect(find.byType(SingleChildScrollView), findsWidgets);
    expect(
      find.byKey(const ValueKey<String>('pastel-connect')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('pastel-server-picker')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
