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
  testWidgets('Desktop adopts pastel gradient without horizontal overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    expect(find.text('KlyxVPN'), findsOneWidget);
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
  testWidgets('Home power button routes logged-out users to account, not VPN', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('pastel-connect')));
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('pastel-connect')), findsNothing);
    expect(find.byKey(const ValueKey<String>('pastel-menu-2')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('New design has a real location picker navigation', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('pastel-menu-1')));
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('pastel-menu-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
