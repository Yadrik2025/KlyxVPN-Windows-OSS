// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/tariffs_page.dart';
import 'package:klyxvpn_windows/app_l10n.dart';

void main() {
  const plan = <String, dynamic>{
    'id': 'windows-free',
    'title': 'Windows Free · 30 днів',
    'duration_days': 30,
    'price_minor': 0,
    'currency': 'UAH',
    'device_limit': 3,
  };
  for (final language in const ['uk', 'ru', 'en']) {
    testWidgets('Tariff card and active subscription translate in $language', (
      tester,
    ) async {
      final expected = switch (language) {
        'ru' => ('Windows Free · 30 дней', '30 дней'),
        'en' => ('Windows Free · 30 days', '30 days'),
        _ => ('Windows Free · 30 днів', '30 днів'),
      };
      LanguageSettings.selected.value = language;
      await tester.binding.setSurfaceSize(const Size(1024, 768));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          supportedLocales: LanguageSettings.supported,
          // ignore: deprecated_member_use
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: TariffsPage(
                plans: const [plan],
                subscription: const {
                  'active': true,
                  'plan': plan,
                  'expires_at': '2026-12-27',
                },
                loggedIn: true,
                loading: false,
                processing: false,
                onRefresh: () {},
                onSelect: (id) async {},
                onRegister: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(expected.$1), findsWidgets);
      expect(find.text(expected.$2), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
