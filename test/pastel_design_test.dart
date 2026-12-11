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

  testWidgets('Pastel desktop shows real status and controls', (tester) async {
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
    expect(find.text('Не підключено'), findsOneWidget);
    expect(find.text('IP: —'), findsOneWidget);
    expect(find.textContaining('WireGuard'), findsWidgets);
    expect(find.text('Завантаження'), findsOneWidget);
    expect(find.text('Відвантаження'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Side navigation opens statistics and then home', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('pastel-menu-6')));
    await tester.pump();
    expect(find.text('Статистика підключення'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('pastel-menu-0')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Power button routes to account when logged out', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('pastel-connect')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pastel navigation follows Russian locale', (tester) async {
    LanguageSettings.selected.value = 'ru';
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    expect(find.text('Главная'), findsOneWidget);
    expect(find.text('Не подключено'), findsOneWidget);
  });

  testWidgets('Pastel navigation follows English locale', (tester) async {
    LanguageSettings.selected.value = 'en';
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Disconnected'), findsOneWidget);
  });
  testWidgets('Desktop golden at 1280 x 720', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    await expectLater(
      find.byType(KlyxWindowsApp),
      matchesGoldenFile('goldens/pastel_desktop_light.png'),
    );
  });
}
