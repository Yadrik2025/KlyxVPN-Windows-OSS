// Display-only conversion; settlement stays on billing server.
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RegionalPricing {
  const RegionalPricing(this.rates, this.quotes, this.detected, this.saved);
  final Map<String, double> rates;
  final Map<String, int> quotes;
  final String detected;
  final String? saved;
  static const codes = ['UAH', 'USD', 'PLN', 'EUR', 'GBP'];
  static const fallback = RegionalPricing({}, {}, 'USD', null);
  static const storage = FlutterSecureStorage();
  static const key = 'klyx_display_currency';
  String get selected => saved ?? detected;
  String get effective =>
      codes.contains(selected) && rates.containsKey(selected)
      ? selected
      : 'UAH';
  static RegionalPricing parse(
    dynamic d,
    String region,
    String? saved, {
    DateTime? now,
  }) {
    if (d is! Map || d['rates'] is! Map || d['quotes'] is! Map) return fallback;
    final stamp = DateTime.tryParse(d['generated_at']?.toString() ?? '');
    if (stamp == null) return fallback;
    final age = (now ?? DateTime.now()).difference(stamp);
    if (age > const Duration(hours: 36) || age < const Duration(minutes: -5))
      return fallback;
    final rates = <String, double>{};
    for (final c in codes) {
      final r = double.tryParse(d['rates'][c]?.toString() ?? '');
      if (r == null || !r.isFinite || r <= 0 || r >= 1000) return fallback;
      rates[c] = r;
    }
    if (rates['UAH'] != 1) return fallback;
    final quotes = <String, int>{};
    for (final e in (d['quotes'] as Map).entries) {
      if (e.key is String &&
          e.value is Map &&
          e.value['uah_minor'] is int &&
          e.value['uah_minor'] > 0)
        quotes[e.key as String] = e.value['uah_minor'] as int;
    }
    return RegionalPricing(
      rates,
      quotes,
      codes.contains(region) ? region : 'UAH',
      codes.contains(saved) ? saved : null,
    );
  }

  static Future<RegionalPricing> load() async {
    final client = http.Client();
    String? saved;
    try {
      saved = await storage.read(key: key);
    } catch (_) {}
    try {
      final r = await Future.wait([
        client.get(Uri.https('klyx.life', '/currency-rates.json')),
        client.get(Uri.https('klyx.life', '/site-currency')),
      ]).timeout(const Duration(seconds: 6));
      if (r[0].statusCode != 200 || r[0].bodyBytes.length > 65536)
        return RegionalPricing(
          {},
          {},
          'UAH',
          codes.contains(saved) ? saved : null,
        );
      return parse(
        jsonDecode(r[0].body),
        r[1].statusCode == 200 ? r[1].body.trim() : 'USD',
        saved,
      );
    } catch (_) {
      return RegionalPricing(
        {},
        {},
        'UAH',
        codes.contains(saved) ? saved : null,
      );
    } finally {
      client.close();
    }
  }

  RegionalPricing choose(String c) =>
      codes.contains(c) && (c == 'UAH' || rates.containsKey(c))
      ? RegionalPricing(rates, quotes, detected, c)
      : this;
  Future<void> persist() async {
    try {
      await storage.write(key: key, value: selected);
    } catch (_) {}
  }

  int? baseMinor(Map<String, dynamic> p) {
    final base = p['price_minor'];
    if (base is! int || base < 0 || base > 100000000 || p['currency'] != 'UAH')
      return null;
    return base;
  }

  int? savingsPercent(
    Map<String, dynamic> plan,
    List<Map<String, dynamic>> plans,
  ) {
    final days = plan['duration_days'];
    final months = days == 90
        ? 3
        : days == 365
        ? 12
        : 0;
    final code = plan['code'];
    if (months == 0 || code is! String || !code.endsWith('_$days')) return null;
    final family = code.substring(0, code.lastIndexOf('_'));
    final monthly = plans
        .where((p) => p['code'] == '${family}_30' && p['duration_days'] == 30)
        .toList();
    if (monthly.length != 1) return null;
    final baseline = baseMinor(monthly.single), cost = baseMinor(plan);
    if (baseline == null ||
        baseline <= 0 ||
        cost == null ||
        cost <= 0 ||
        cost >= baseline * months)
      return null;
    final percent = ((baseline * months - cost) * 100 / (baseline * months))
        .floor();
    return percent > 0 ? percent : null;
  }

  String? format(Map<String, dynamic> p) {
    final base = p['price_minor'];
    if (base is! int || base < 0 || base > 100000000 || p['currency'] != 'UAH')
      return null;
    final minor = (base / (rates[effective] ?? 1)).round();
    return effective == 'UAH'
        ? (minor / 100).toStringAsFixed(2) + ' ₴'
        : '≈ ' + effective + ' ' + (minor / 100).toStringAsFixed(2);
  }
}
