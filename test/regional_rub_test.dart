import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/regional_pricing.dart';

void main() {
  final now = DateTime.utc(2026, 12, 5);
  final data = <String, dynamic>{
    'generated_at': now.toIso8601String(),
    'rates': {
      'UAH': '1',
      'USD': '45',
      'PLN': '11',
      'EUR': '49',
      'GBP': '58',
      'RUB': '0.5',
    },
    'quotes': {},
    'rub_reference': {'source': 'NBK', 'date': '2026-12-05'},
  };
  final plan = <String, dynamic>{
    'currency': 'UAH',
    'price_minor': 3900,
    'code': 'basic_30',
  };
  test('RUB is unavailable even with valid reference quote', () {
    final p = RegionalPricing.parse(data, 'RUB', 'RUB', now: now);
    expect(p.effective, 'UAH');
    expect(p.rates.containsKey('RUB'), false);
    expect(p.choose('RUB').effective, 'UAH');
    expect(p.format(plan), contains('39.00'));
    expect(plan['price_minor'], 3900);
  });
  test('missing RUB preserves USD', () {
    final p = RegionalPricing.parse(
      {...data, 'rub_reference': null},
      'USD',
      null,
      now: now,
    );
    expect(p.effective, 'USD');
    expect(p.choose('UAH').effective, 'UAH');
  });
  test('savings uses billing amounts and same plan family', () {
    final p = RegionalPricing.parse(data, 'UAH', null, now: now);
    final one = {...plan, 'duration_days': 30};
    final three = {
      ...plan,
      'code': 'basic_90',
      'duration_days': 90,
      'price_minor': 9900,
    };
    final year = {
      ...plan,
      'code': 'basic_365',
      'duration_days': 365,
      'price_minor': 34900,
    };
    expect(p.savingsPercent(three, [one, three]), 15);
    expect(p.savingsPercent(year, [one, year]), 25);
    expect(p.savingsPercent(year, [three, year]), isNull);
  });
  test('stale rate fallback', () {
    expect(
      RegionalPricing.parse(
        data,
        'RUB',
        null,
        now: now.add(const Duration(days: 2)),
      ).effective,
      'UAH',
    );
  });
}
