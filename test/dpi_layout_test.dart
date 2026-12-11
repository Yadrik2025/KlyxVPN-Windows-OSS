// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/app_l10n.dart';

void main() {
  testWidgets('At effective 1024x576 the VPN controls remain accessible', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    LanguageSettings.selected.value = 'uk';
    await tester.binding.setSurfaceSize(const Size(1024, 576));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    expect(
      find.byKey(const ValueKey<String>('pastel-connect')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('pastel-connection-status')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('pastel-server-picker')),
      findsOneWidget,
    );
    expect(find.byType(SingleChildScrollView), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
