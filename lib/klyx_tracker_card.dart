// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'dns_preferences.dart';

/// Preferences may be saved before the independent DNS service is available.
class KlyxTrackerCard extends StatelessWidget {
  const KlyxTrackerCard({super.key, required this.allowed, this.preferences, this.adsAllowed = false});
  final bool allowed;
  final bool adsAllowed;
  final DnsPreferences? preferences;

  @override
  Widget build(BuildContext context) {
    if (!allowed && !adsAllowed) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final copy = switch (lang) {
      'uk' => ('Блокування трекерів', 'Окремий режим ще недоступний', 'Реклама (новий режим)', 'Налаштування для майбутньої активації. Не змінюють чинний DNS.', 'Помилка збереження. Перепідключіть VPN.'),
      'ru' => ('Блокировка трекеров', 'Отдельный режим пока недоступен', 'Реклама (новый режим)', 'Настройки для будущей активации. Текущий DNS не меняется.', 'Ошибка сохранения. Переподключите VPN.'),
      'pl' => ('Blokowanie trackerów', 'Oddzielny tryb jeszcze niedostępny', 'Reklamy (nowy tryb)', 'Ustawienia przyszłej aktywacji. Obecny DNS bez zmian.', 'Błąd zapisu. Połącz VPN ponownie.'),
      'nl' => ('Trackers blokkeren', 'Aparte modus nog niet beschikbaar', 'Advertenties (nieuwe modus)', 'Instellingen voor toekomstige activering. Huidige DNS blijft gelijk.', 'Opslaan mislukt. Verbind VPN opnieuw.'),
      _ => ('Tracker blocking', 'Separate mode not available yet', 'Ads (new mode)', 'Preferences for future activation. Current DNS is unchanged.', 'Could not save. Reconnect VPN.'),
    };
    Widget content(DnsPreferences? p) {
      final ready = p != null && p.state != null && !p.busy && !p.failed;
      // Keep this separate from the existing legacy Shield switch.
      return Card(
        key: const ValueKey('klyx_tracker_card'),
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (adsAllowed)
            SwitchListTile.adaptive(
              key: const ValueKey('klyx_dns_ads_switch'),
              dense: true,
              title: Text(copy.$3, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              value: p?.ads ?? false,
              onChanged: ready && p.adsAllowed ? (v) => p.change(ads: v, trackers: p.trackersAllowed && p.trackers) : null,
            ),
          if (allowed)
            SwitchListTile.adaptive(
              key: const ValueKey('klyx_tracker_switch'),
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              secondary: Icon(Icons.visibility_off_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 24),
              title: Text(copy.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              subtitle: Text(p?.failed == true ? copy.$5 : p?.state != null ? copy.$4 : copy.$2, style: const TextStyle(fontSize: 11)),
              value: p?.trackers ?? false,
              onChanged: ready && p.trackersAllowed ? (v) => p.change(trackers: v, ads: p.adsAllowed && p.ads) : null,
            ),
          if (!allowed) Padding(padding: const EdgeInsets.all(8), child: Text(p?.failed == true ? copy.$5 : copy.$4, style: const TextStyle(fontSize: 11))),
        ]),
      );
    }
    final p = preferences;
    return p == null ? content(null) : ListenableBuilder(listenable: p, builder: (_, __) => content(p));
  }
}
