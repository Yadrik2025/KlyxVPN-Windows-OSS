// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/tariffs_page.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/klyx_theme.dart';

void main() {
  const paid = <String, dynamic>{
    'id': 'paid',
    'title': 'TestPay',
    'duration_days': 30,
    'price_minor': 1000,
    'currency': 'UAH',
    'device_limit': 3,
  };
  const free = <String, dynamic>{
    'id': 'free',
    'title': 'Windows Free',
    'duration_days': 30,
    'price_minor': 0,
    'currency': 'UAH',
    'device_limit': 3,
    'speed_limit_enabled': true,
    'download_mbps': 50,
    'upload_mbps': 50,
  };
  test('ISO timestamp displayed as human readable date', () {
    expect(
      TariffsPage.formatExpiry('2027-01-01T12:47:21.851514+00:00'),
      '01.01.2027',
    );
    expect(TariffsPage.formatExpiry('invalid'), '');
  });
  for (final language in ['uk', 'ru', 'en']) {
    for (final dark in [false, true]) {
      testWidgets(
        'paid tariff: readable disabled button, no Free activation, aligned cards $language $dark',
        (tester) async {
          LanguageSettings.selected.value = language;
          await tester.binding.setSurfaceSize(const Size(650, 620));
          addTearDown(() async {
            await tester.binding.setSurfaceSize(null);
            LanguageSettings.selected.value = 'system';
          });
          var selected = 0;
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              supportedLocales: LanguageSettings.supported,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: ThemeData(
                brightness: dark ? Brightness.dark : Brightness.light,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: TariffsPage(
                    plans: const [free, paid],
                    subscription: const {
                      'active': true,
                      'plan': paid,
                      'expires_at': '2027-01-01T12:47:21.851514+00:00',
                    },
                    loggedIn: true,
                    loading: false,
                    processing: false,
                    onRefresh: () {},
                    onSelect: (id) async {
                      selected++;
                    },
                    onRegister: () {},
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.textContaining('01.01.2027'), findsOneWidget);
          expect(find.textContaining('2027-01-01T'), findsNothing);
          final buttons = find.byType(FilledButton);
          expect(buttons, findsNWidgets(2));
          final a = tester.widget<FilledButton>(buttons.at(0)),
              b = tester.widget<FilledButton>(buttons.at(1));
          expect(a.onPressed, isNull);
          expect(b.onPressed, isNull);
          final disabled = {WidgetState.disabled};
          expect(
            b.style!.foregroundColor!.resolve(disabled),
            KlyxPalette(dark).success,
          );
          expect(
            b.style!.backgroundColor!.resolve(disabled),
            KlyxPalette(dark).row,
          );
          expect(
            (tester.getTopLeft(buttons.at(0)).dy -
                    tester.getTopLeft(buttons.at(1)).dy)
                .abs(),
            lessThan(1),
          );
          await tester.tap(buttons.at(0), warnIfMissed: false);
          expect(selected, 0);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
