import 'package:flutter/widgets.dart';

/// Presentation guard only. Server enrollment MUST enforce the same policy.
class NodeAccess {
  static bool canChoose(Map<String, dynamic> node) {
    if (node['enabled'] == false || node['enabled'] == 0) return false;
    if (node['available_for_account'] == false) return false;
    if (node['maintenance'] == true || node['maintenance'] == 1) {
      return false;
    }
    final tier = node['tier']?.toString().toLowerCase();
    // Never assume Premium access when the API omits the entitlement flag.
    if (tier == 'premium' && node['available_for_account'] != true) {
      return false;
    }
    final status = (node['status'] ?? node['state'] ?? '')
        .toString()
        .toLowerCase();
    if (status == 'disabled' ||
        status == 'offline' ||
        status == 'inactive' ||
        status == 'error') {
      return false;
    }
    final id = node['id']?.toString();
    return id != null && id.isNotEmpty;
  }

  static String message(Map<String, dynamic> node, Locale locale) {
    final maintenance = node['maintenance'] == true || node['maintenance'] == 1;
    if (maintenance) {
      return switch (locale.languageCode) {
        'uk' => 'Технічне обслуговування',
        'ru' => 'Техническое обслуживание',
        'pl' => 'Konserwacja',
        'nl' => 'Onderhoud',
        _ => 'Maintenance',
      };
    }
    final premium = node['tier']?.toString().toLowerCase() == 'premium';
    if (premium) {
      return switch (locale.languageCode) {
        'uk' => 'Потрібен Premium',
        'ru' => 'Нужен Premium',
        'pl' => 'Wymagany Premium',
        'nl' => 'Premium vereist',
        _ => 'Premium required',
      };
    }
    return switch (locale.languageCode) {
      'uk' => 'Недоступний для акаунта',
      'ru' => 'Недоступен для аккаунта',
      'pl' => 'Niedostępny dla konta',
      'nl' => 'Niet beschikbaar voor account',
      _ => 'Not available for account',
    };
  }
}
