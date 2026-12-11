// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/country_flag.dart';
void main() {
  for (final code in ['UA','PL','NL','US','DE','FR','GB']) {
    testWidgets('Painted flag $code', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Center(child: CountryFlag(countryCode: code))));
      expect(find.byKey(ValueKey('country-flag-$code')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
