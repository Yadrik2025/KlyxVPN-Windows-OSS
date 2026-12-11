import 'package:flutter/widgets.dart';

/// Local filtering only. Real authorization and node discovery are performed
/// by the authenticated billing API, not by a client-side filter.
class LocationSearch {
  static List<Map<String, dynamic>> filter(
    List<Map<String, dynamic>> nodes,
    String query, {
    String Function(Map<String, dynamic>)? displayName,
  }) {
    final words = query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(8)
        .toList();
    if (words.isEmpty) return nodes;
    return nodes.where((node) {
      final values = <String>[
        node['country_code']?.toString() ?? '',
        node['country']?.toString() ?? '',
        node['city']?.toString() ?? '',
        node['name']?.toString() ?? '',
        if (displayName != null) displayName(node),
      ];
      final text = values.join(' ').toLowerCase();
      return words.every(text.contains);
    }).toList();
  }

  static String hint(Locale locale) => switch (locale.languageCode) {
    'uk' => 'Пошук країни або міста',
    'ru' => 'Поиск страны или города',
    'pl' => 'Szukaj kraju lub miasta',
    'nl' => 'Zoek land of stad',
    _ => 'Search country or city',
  };

  static String empty(Locale locale) => switch (locale.languageCode) {
    'uk' => 'За вашим запитом локацій немає',
    'ru' => 'По вашему запросу локаций нет',
    'pl' => 'Brak lokalizacji dla tego wyszukiwania',
    'nl' => 'Geen locaties voor deze zoekopdracht',
    _ => 'No locations match your search',
  };
}
