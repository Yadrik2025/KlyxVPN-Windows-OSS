// Small, locale-aware tooltip vocabulary for the icon-only Windows rail.
// Mirrors the same language selection as the rest of KlyxVPN.
import 'package:flutter/widgets.dart';

String compactNavigationLabel(Locale locale, int page) {
  const translations = <String, Map<int, String>>{
    'uk': <int, String>{
      0: 'Головна',
      1: 'Локації',
      6: 'Статистика',
      2: 'Акаунт',
      5: 'Тарифи',
      3: 'Налаштування',
      4: 'Допомога',
    },
    'ru': <int, String>{
      0: 'Главная',
      1: 'Локации',
      6: 'Статистика',
      2: 'Аккаунт',
      5: 'Тарифы',
      3: 'Настройки',
      4: 'Помощь',
    },
    'en': <int, String>{
      0: 'Home',
      1: 'Locations',
      6: 'Statistics',
      2: 'Account',
      5: 'Plans',
      3: 'Settings',
      4: 'Help',
    },
    'pl': <int, String>{
      0: 'Strona główna',
      1: 'Lokalizacje',
      6: 'Statystyki',
      2: 'Konto',
      5: 'Plany',
      3: 'Ustawienia',
      4: 'Pomoc',
    },
    'nl': <int, String>{
      0: 'Startpagina',
      1: 'Locaties',
      6: 'Statistieken',
      2: 'Account',
      5: 'Abonnementen',
      3: 'Instellingen',
      4: 'Hulp',
    },
  };
  return (translations[locale.languageCode] ?? translations['en']!)[page] ?? '';
}
