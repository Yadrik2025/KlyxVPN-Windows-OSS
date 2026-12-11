// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageSettings.selected.value = 'system';
  });

  test('Translation maps still support the older navigation translations', () {
    const key = 'Підключення';
    for (final locale in const [
      Locale('en'),
      Locale('ru'),
      Locale('pl'),
      Locale('nl'),
    ]) {
      expect(LanguageSettings.translate(locale, key), isNot(key));
    }
    expect(LanguageSettings.translate(const Locale('uk'), key), key);
  });

  test('Manual language selection persists', () async {
    await LanguageSettings.setLanguage('pl');
    expect(LanguageSettings.locale?.languageCode, 'pl');
    await LanguageSettings.load();
    expect(LanguageSettings.selected.value, 'pl');
    await LanguageSettings.setLanguage('system');
    expect(LanguageSettings.locale, null);
  });

  testWidgets(
    'Main window language changes without restart for supported locales',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      LanguageSettings.selected.value = 'en';
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Disconnected'), findsOneWidget);
      LanguageSettings.selected.value = 'ru';
      await tester.pump();
      expect(find.text('Главная'), findsOneWidget);
      expect(find.text('Не подключено'), findsOneWidget);
      LanguageSettings.selected.value = 'uk';
      await tester.pump();
      expect(find.text('Головна'), findsOneWidget);
      expect(find.text('Не підключено'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
