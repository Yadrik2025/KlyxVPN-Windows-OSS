// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/location_search.dart';
import 'package:klyxvpn_windows/vpn/country_flag.dart';

void main() {
  final nodes = <Map<String, dynamic>>[
    {'id': 'a', 'country_code': 'PL', 'country': 'Poland', 'city': 'Warsaw'},
    {
      'id': 'b',
      'country_code': 'NL',
      'country': 'Netherlands',
      'city': 'Amsterdam',
    },
    {'id': 'c', 'country_code': 'DE', 'country': 'Germany', 'city': 'Berlin'},
  ];

  test('Location search supports city and ISO country code', () {
    expect(LocationSearch.filter(nodes, '').length, 3);
    expect(LocationSearch.filter(nodes, ' NL ').single['id'], 'b');
    expect(LocationSearch.filter(nodes, 'berLIN').single['id'], 'c');
    expect(LocationSearch.filter(nodes, 'poland warsaw').single['id'], 'a');
    expect(LocationSearch.filter(nodes, 'abc'), isEmpty);
    expect(LocationSearch.filter(nodes, 'pl').single['id'], 'a');
  });

  test('Location search supports localized visible names', () {
    expect(
      LocationSearch.filter(
        nodes,
        'Польща',
        displayName: (node) =>
            node['country_code'] == 'PL' ? 'Польща' : node['country'] as String,
      ).single['id'],
      'a',
    );
    expect(LocationSearch.hint(const Locale('uk')), contains('Пошук'));
    expect(LocationSearch.hint(const Locale('ru')), contains('Поиск'));
    expect(LocationSearch.hint(const Locale('en')), contains('Search'));
  });

  testWidgets('Unsupported country renders an ISO badge, not a blank globe', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CountryFlag(countryCode: 'CA', width: 32, height: 22),
        ),
      ),
    );
    expect(find.text('CA'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Known country flag retains original custom painting', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CountryFlag(countryCode: 'PL', width: 32, height: 22),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('country-flag-PL')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
