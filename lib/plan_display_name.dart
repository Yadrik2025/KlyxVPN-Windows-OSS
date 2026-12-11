import 'package:flutter/widgets.dart';

/// Billing titles may contain a Ukrainian duration. Show it in the UI language.
class PlanDisplayName {
  static final RegExp _durationSuffix = RegExp(
    r'\s*[·•\-–]\s*(\d+)\s*(?:днів|день|дня|дней|дни|days?|dagen|dni)\s*$',
    caseSensitive: false,
    unicode: true,
  );

  static String duration(int days, Locale locale) {
    if (days < 0) return '';
    switch (locale.languageCode) {
      case 'uk':
        final mod10 = days % 10, mod100 = days % 100;
        final unit = mod10 == 1 && mod100 != 11
            ? 'день'
            : mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)
            ? 'дні'
            : 'днів';
        return '$days $unit';
      case 'ru':
        final mod10 = days % 10, mod100 = days % 100;
        final unit = mod10 == 1 && mod100 != 11
            ? 'день'
            : mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)
            ? 'дня'
            : 'дней';
        return '$days $unit';
      case 'pl':
        return '$days ${days == 1 ? 'dzień' : 'dni'}';
      case 'nl':
        return '$days ${days == 1 ? 'dag' : 'dagen'}';
      default:
        return '$days ${days == 1 ? 'day' : 'days'}';
    }
  }

  static String title(String? rawTitle, Locale locale, {int? durationDays}) {
    final raw = rawTitle?.trim() ?? '';
    if (raw.isEmpty) return 'VPN';
    final match = _durationSuffix.firstMatch(raw);
    if (match == null) return raw;
    final days = durationDays ?? int.tryParse(match.group(1) ?? '');
    if (days == null) return raw;
    final base = raw.substring(0, match.start).trimRight();
    if (base.isEmpty) return duration(days, locale);
    return '$base · ${duration(days, locale)}';
  }
}
