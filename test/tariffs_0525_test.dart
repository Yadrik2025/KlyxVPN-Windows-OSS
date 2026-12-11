// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/tariffs_page.dart';
import 'package:klyxvpn_windows/regional_pricing.dart';
import 'package:klyxvpn_windows/currency_flag.dart';
import 'package:klyxvpn_windows/app_l10n.dart';

void main() {
  final plans = <Map<String, dynamic>>[
    for (final name in ['Basic', 'Plus', 'Premium'])
      for (final term in [30, 90, 365])
        {
          'id': '${name.toLowerCase()}_$term',
          'code': '${name.toLowerCase()}_$term',
          'title': name,
          'currency': 'UAH',
          'price_minor': term == 30
              ? 3900
              : term == 90
              ? 9900
              : 34900,
          'duration_days': term,
          'device_limit': 3,
          'speed_limit_enabled': true,
          'download_mbps': 100,
          'upload_mbps': 100,
          'planned_features': [
            'shield',
            'priority_support',
            'premium_locations',
          ],
        },
  ];
  for (final lang in ['uk', 'ru', 'en', 'pl', 'nl']) {
    for (final dark in [false, true]) {
      testWidgets('0525 tariff menu and checkout $lang dark=$dark', (
        tester,
      ) async {
        FlutterSecureStorage.setMockInitialValues({});
        await tester.binding.setSurfaceSize(const Size(650, 450));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        var selected = '';
        var register = 0;
        final pricing = RegionalPricing(
          {'UAH': 1, 'USD': 45, 'PLN': 11, 'EUR': 49, 'GBP': 58},
          {},
          'UAH',
          null,
        );
        Widget app(bool loggedIn) => MaterialApp(
          locale: Locale(lang),
          supportedLocales: LanguageSettings.supported,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
            fontFamily: 'Manrope',
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: TariffsPage(
                plans: plans,
                loggedIn: loggedIn,
                loading: false,
                processing: false,
                livePricing: true,
                initialPricing: pricing,
                onRefresh: () {},
                onSelect: (id) async {
                  selected = id;
                },
                onRegister: () {
                  register++;
                },
              ),
            ),
          ),
        );
        await tester.pumpWidget(app(true));
        await tester.pumpAndSettle();
        expect(find.text('39.00 ₴'), findsNWidgets(3));
        expect(find.byIcon(Icons.workspace_premium_outlined), findsOneWidget);
        final picker = find.byKey(const ValueKey('billing_currency'));
        await tester.tap(picker);
        await tester.pumpAndSettle();
        expect(find.byType(CurrencyFlag), findsNWidgets(6));
        expect(find.text('RUB'), findsNothing);
        await tester.tap(find.text('USD'));
        await tester.pumpAndSettle();
        expect(find.text('≈ USD 0.87'), findsNWidgets(3));
        expect(
          await RegionalPricing.storage.read(key: RegionalPricing.key),
          'USD',
        );
        await tester.tap(find.byKey(const ValueKey('billing_period_90')));
        await tester.pumpAndSettle();
        expect(find.textContaining('15%'), findsNWidgets(3));
        final button = find.byType(FilledButton).first;
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(selected, 'basic_90');
        expect(register, 0);
        await tester.pumpWidget(app(false));
        await tester.pumpAndSettle();
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(register, 1);
        expect(selected, 'basic_90');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
