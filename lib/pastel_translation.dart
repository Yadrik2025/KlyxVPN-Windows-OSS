// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Translations used by the phone-inspired Windows shell.
/// No network dependency; switching the existing language setting updates UI.
String pastelTranslate(BuildContext context, String source) {
  final lang = Localizations.localeOf(context).languageCode;
  const messages = <String, Map<String, String>>{
    'Головна': {'ru': 'Главная', 'en': 'Home'},
    'Локації': {'ru': 'Локации', 'en': 'Locations'},
    'Статистика': {'ru': 'Статистика', 'en': 'Statistics'},
    'Акаунт': {'ru': 'Аккаунт', 'en': 'Account'},
    'Тарифи': {'ru': 'Тарифы', 'en': 'Plans'},
    'Налаштування': {'ru': 'Настройки', 'en': 'Settings'},
    'Допомога': {'ru': 'Поддержка', 'en': 'Help'},
    'KlyxVPN для Windows': {
      'ru': 'KlyxVPN для Windows',
      'en': 'KlyxVPN for Windows',
    },
    'Ваш захищений простір': {
      'ru': 'Ваше защищённое пространство',
      'en': 'Your secure space',
    },
    'Підключено': {'ru': 'Подключено', 'en': 'Connected'},
    'Перевірка з’єднання': {
      'ru': 'Проверка соединения',
      'en': 'Checking connection',
    },
    'Не підключено': {'ru': 'Не подключено', 'en': 'Disconnected'},
    'Стан підключення невідомий': {
      'ru': 'Состояние подключения неизвестно',
      'en': 'Unknown connection status',
    },
    'Захистіть інтернет одним натисканням': {
      'ru': 'Защитите интернет одним нажатием',
      'en': 'Protect your connection with one click',
    },
    'VPN-з’єднання захищене': {
      'ru': 'VPN-соединение защищено',
      'en': 'VPN connection secured',
    },
    'Очікуємо підтвердження WireGuard': {
      'ru': 'Ожидаем подтверждения WireGuard',
      'en': 'Waiting for WireGuard verification',
    },
    'Оберіть VPN-локацію': {
      'ru': 'Выберите VPN-локацию',
      'en': 'Choose a VPN location',
    },
    'VPN активний': {'ru': 'VPN активен', 'en': 'VPN active'},
    'Натисніть, щоб вибрати сервер': {
      'ru': 'Нажмите, чтобы выбрать сервер',
      'en': 'Click to choose a server',
    },
    'Завантаження': {'ru': 'Загрузка', 'en': 'Download'},
    'Відвантаження': {'ru': 'Отдача', 'en': 'Upload'},
    'Протокол: WireGuard': {
      'ru': 'Протокол: WireGuard',
      'en': 'Protocol: WireGuard',
    },
    'Статистика підключення': {
      'ru': 'Статистика подключения',
      'en': 'Connection statistics',
    },
    'Реальні дані VPN-з’єднання': {
      'ru': 'Реальные данные VPN-соединения',
      'en': 'Live VPN connection data',
    },
    'Відключити VPN': {'ru': 'Отключить VPN', 'en': 'Disconnect VPN'},
    'Підключити VPN': {'ru': 'Подключить VPN', 'en': 'Connect VPN'},
    'Завантажити': {'ru': 'Скачать', 'en': 'Download'},
  };
  if (lang == 'uk') return source;
  return messages[source]?[lang] ?? messages[source]?['en'] ?? source;
}
