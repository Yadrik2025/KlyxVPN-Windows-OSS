// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/compact_navigation_labels.dart';
import 'package:klyxvpn_windows/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageSettings.selected.value = 'uk';
  });

  const expected = <String, List<String>>{
    'uk': [
      'Головна',
      'Локації',
      'Статистика',
      'Акаунт',
      'Тарифи',
      'Налаштування',
      'Допомога',
    ],
    'ru': [
      'Главная',
      'Локации',
      'Статистика',
      'Аккаунт',
      'Тарифы',
      'Настройки',
      'Помощь',
    ],
    'en': [
      'Home',
      'Locations',
      'Statistics',
      'Account',
      'Plans',
      'Settings',
      'Help',
    ],
    'pl': [
      'Strona główna',
      'Lokalizacje',
      'Statystyki',
      'Konto',
      'Plany',
      'Ustawienia',
      'Pomoc',
    ],
    'nl': [
      'Startpagina',
      'Locaties',
      'Statistieken',
      'Account',
      'Abonnementen',
      'Instellingen',
      'Hulp',
    ],
  };
  const pages = [0, 1, 6, 2, 5, 3, 4];

  test('All compact rail labels translated for every supported language', () {
    for (final language in expected.keys) {
      final locale = Locale(language);
      for (var i = 0; i < pages.length; i++) {
        expect(
          compactNavigationLabel(locale, pages[i]),
          expected[language]![i],
        );
      }
    }
  });

  for (final language in expected.keys) {
    testWidgets('Tooltip labels follow selected $language locale', (
      tester,
    ) async {
      LanguageSettings.selected.value = language;
      await tester.binding.setSurfaceSize(const Size(760, 540));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();

      expect(find.byKey(const ValueKey('pastel-compact-rail')), findsOneWidget);
      for (final label in expected[language]!) {
        expect(find.byTooltip(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Tooltip updates when interface language switches in-app', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(760, 540));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    expect(find.byTooltip('Головна'), findsOneWidget);

    LanguageSettings.selected.value = 'ru';
    await tester.pump();
    expect(find.byTooltip('Главная'), findsOneWidget);
    expect(find.byTooltip('Головна'), findsNothing);

    LanguageSettings.selected.value = 'en';
    await tester.pump();
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.byTooltip('Главная'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
