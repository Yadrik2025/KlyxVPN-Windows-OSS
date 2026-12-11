// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'shield_status.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Opt-in is applied on next connection only, and only on a healthy node.
/// Never restart an active VPN tunnel automatically when a preference changes.
class KlyxShieldCard extends StatefulWidget {
  const KlyxShieldCard({
    super.key,
    this.sessionUsesShieldDns = false,
    this.compact = false,
    this.verificationPending = false,
    this.standaloneStatus,
    this.managedStatus = false,
    this.dnsProbePassed,
    this.operationPending = false,
    this.onPreferenceChanged,
  });

  /// True only when the app itself configured Shield DNS and confirmed a
  /// recent WireGuard handshake; this is NOT proof of leak-free traffic.
  final bool sessionUsesShieldDns;
  final bool compact;
  final bool verificationPending;
  final String? standaloneStatus;
  final bool managedStatus;
  final bool? dnsProbePassed;
  final bool operationPending;
  final Future<void> Function(bool)? onPreferenceChanged;
  static const preferenceKey = 'klyx.shield.requested.v1';
  static const requiresHealthyNode = true;
  @override
  State<KlyxShieldCard> createState() => _KlyxShieldCardState();
}

class _KlyxShieldCardState extends State<KlyxShieldCard> {
  bool requested = false;
  bool loaded = false;

  String tr(
    BuildContext context,
    String uk,
    String en,
    String ru,
    String pl,
    String nl,
  ) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'uk':
        return uk;
      case 'ru':
        return ru;
      case 'pl':
        return pl;
      case 'nl':
        return nl;
      default:
        return en;
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() {
          requested = prefs.getBool(KlyxShieldCard.preferenceKey) ?? false;
          loaded = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => loaded = true);
      }
    }
  }

  Future<void> _change(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setBool(KlyxShieldCard.preferenceKey, value)) {
        throw StateError("Preference write failed");
      }
      if (mounted) {
        setState(() => requested = value);
      }
      await widget.onPreferenceChanged?.call(value);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'Не вдалося зберегти Klyx Shield.',
              'Could not save Klyx Shield.',
              'Не удалось сохранить Klyx Shield.',
              'Nie udało się zapisać Klyx Shield.',
              'Klyx Shield kon niet worden opgeslagen.',
            ),
          ),
        ),
      );
    }
  }

  String _verificationMessage(BuildContext context) => tr(
    context,
    'Перевіряємо доступ до Klyx Shield',
    'Checking Klyx Shield access',
    'Проверяем доступ к Klyx Shield',
    'Sprawdzanie dostępu do Klyx Shield',
    'Klyx Shield-toegang controleren',
  );

  // A preference is not a verified DNS session.
  Widget _premiumCompact(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final blue = dark ? const Color(0xff92b5ff) : const Color(0xff3164df);
    final active = widget.sessionUsesShieldDns;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final status = shieldStatus(
      requested: requested,
      access: widget.verificationPending && !widget.operationPending
          ? null
          : true,
      busy: widget.operationPending,
      vpnConfigured: active,
      failed: requested && widget.dnsProbePassed == false,
      probeOk: requested && widget.dnsProbePassed == true,
    );
    final subtitle =
        (widget.managedStatus
            ? status.label(Localizations.localeOf(context).languageCode)
            : null) ??
        widget.standaloneStatus ??
        (widget.verificationPending
            ? _verificationMessage(context)
            : active
            ? (requested
                  ? tr(
                      context,
                      'DNS Shield активний',
                      'Shield DNS active',
                      'DNS Shield активен',
                      'DNS Shield aktywny',
                      'Shield-DNS actief',
                    )
                  : tr(
                      context,
                      'Вимкнеться після перепідключення',
                      'Off after reconnect',
                      'Выключится после переподключения',
                      'Wyłączy się po ponownym połączeniu',
                      'Uit na opnieuw verbinden',
                    ))
            : requested
            ? tr(
                context,
                'Після перепідключення на підтримуваному сервері',
                'After reconnecting on a supported server',
                'После переподключения на поддерживаемом сервере',
                'Po ponownym połączeniu na obsługiwanym serwerze',
                'Na opnieuw verbinden met een ondersteunde server',
              )
            : tr(
                context,
                'Блокування реклами та трекерів через DNS',
                'Block ads and trackers via DNS',
                'Блокировка рекламы и трекеров через DNS',
                'Blokowanie reklam i trackerów przez DNS',
                'Advertenties en trackers blokkeren via DNS',
              ));
    return AnimatedContainer(
      key: const ValueKey('klyx_shield_card'),
      duration: duration,
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        gradient: LinearGradient(
          colors: dark
              ? const [Color(0xff1c2b4c), Color(0xff202e50)]
              : const [Color(0xfffdfdff), Color(0xffedf3ff)],
        ),
        border: Border.all(
          color: blue.withValues(alpha: requested ? .32 : .14),
        ),
        boxShadow: [
          BoxShadow(
            color: blue.withValues(alpha: dark ? .09 : (requested ? .13 : .05)),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: SwitchTheme(
          data: SwitchThemeData(
            thumbColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? (dark ? const Color(0xff7888a5) : const Color(0xffbec8dc))
                  : Colors.white,
            ),
            trackColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? const Color(0xff2278f3)
                  : (dark ? const Color(0xff4a5876) : const Color(0xffd8e1f1)),
            ),
            trackOutlineColor: WidgetStatePropertyAll(
              blue.withValues(alpha: .20),
            ),
          ),
          child: SwitchListTile(
            key: const ValueKey('klyx_shield_request'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            secondary: AnimatedContainer(
              duration: duration,
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: requested || active
                      ? const [Color(0xff76b8ff), Color(0xff3659e7)]
                      : (dark
                            ? const [Color(0xff35466a), Color(0xff293655)]
                            : const [Color(0xffedf2ff), Color(0xffdce6fb)]),
                ),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.white.withValues(alpha: .5)),
              ),
              child: Icon(
                active ? Icons.verified_user_rounded : Icons.shield_outlined,
                size: 22,
                color: requested || active ? Colors.white : blue,
              ),
            ),
            title: Text(
              'Klyx Shield',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: dark ? const Color(0xffe9efff) : const Color(0xff152449),
              ),
            ),
            subtitle: Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.25,
                color: dark ? const Color(0xffaebddd) : const Color(0xff546787),
              ),
            ),
            value: requested,
            onChanged: loaded && !widget.verificationPending ? _change : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.compact
      ? _premiumCompact(context)
      : Card(
          key: const ValueKey('klyx_shield_card'),
          child: Padding(
            padding: widget.compact
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 2)
                : const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile.adaptive(
                  key: const ValueKey('klyx_shield_request'),
                  contentPadding: EdgeInsets.zero,
                  dense: widget.compact,
                  secondary: const Icon(Icons.shield_outlined),
                  title: Text(
                    widget.compact
                        ? tr(
                            context,
                            'Блокування реклами',
                            'Block ads',
                            'Блокировка рекламы',
                            'Blokowanie reklam',
                            'Advertenties blokkeren',
                          )
                        : 'Klyx Shield · Beta',
                  ),
                  subtitle: Text(
                    widget.verificationPending
                        ? _verificationMessage(context)
                        : widget.compact && widget.sessionUsesShieldDns
                        ? (requested
                              ? tr(
                                  context,
                                  'DNS Shield активний',
                                  'Shield DNS active',
                                  'DNS Shield активен',
                                  'DNS Shield aktywny',
                                  'Shield-DNS actief',
                                )
                              : tr(
                                  context,
                                  'Вимкнеться після перепідключення',
                                  'Off after reconnect',
                                  'Выключится после переподключения',
                                  'Wylaczy sie po ponownym polaczeniu',
                                  'Uit na opnieuw verbinden',
                                ))
                        : requested
                        ? tr(
                            context,
                            'Після перепідключення на підтримуваному сервері',
                            'After reconnecting on a supported server',
                            'После переподключения на поддерживаемом сервере',
                            'Po ponownym połączeniu na obsługiwanym serwerze',
                            'Na opnieuw verbinden met een ondersteunde server',
                          )
                        : tr(
                            context,
                            'Блокування реклами та трекерів',
                            'Block ads and trackers',
                            'Блокировка рекламы и трекеров',
                            'Blokowanie reklam i trackerów',
                            'Advertenties en trackers blokkeren',
                          ),
                  ),
                  value: requested,
                  onChanged: loaded && !widget.verificationPending
                      ? _change
                      : null,
                ),
                if (!widget.compact && widget.sessionUsesShieldDns) ...[
                  Text(
                    tr(
                      context,
                      'DNS Klyx Shield вибрано для поточного VPN-з’єднання. Це не гарантія відсутності витоків.',
                      'Klyx Shield DNS is selected for this VPN session. This does not certify leak protection.',
                      'DNS Klyx Shield выбран для текущего VPN-соединения. Это не гарантия отсутствия утечек.',
                      'DNS Klyx Shield wybrano dla bieżącego połączenia VPN. Nie gwarantuje to braku wycieków.',
                      'Klyx Shield DNS is geselecteerd voor deze VPN-sessie. Dit garandeert geen bescherming tegen lekken.',
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                ],
                if (!widget.compact &&
                    widget.sessionUsesShieldDns &&
                    !requested) ...[
                  Text(
                    tr(
                      context,
                      'Вимкнення Klyx Shield застосовується після перепідключення VPN. Поточний тунель ще використовує DNS Shield.',
                      'Turning off Klyx Shield takes effect after VPN reconnects. This tunnel still uses Shield DNS.',
                      'Отключение Klyx Shield вступит в силу после переподключения VPN. Текущий туннель всё ещё использует DNS Shield.',
                      'Wyłączenie Klyx Shield zacznie obowiązywać po ponownym połączeniu VPN. Ten tunel nadal używa DNS Shield.',
                      'Uitschakelen van Klyx Shield werkt na een nieuwe VPN-verbinding. Deze tunnel gebruikt nog Shield DNS.',
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                ],
                if (!widget.compact)
                  Text(
                    tr(
                      context,
                      'Лише сервери з підтвердженим Klyx Shield. Якщо перевірка перед підключенням не пройшла — використовується звичайний DNS. Відмова DNS під час з’єднання не перемикає його автоматично. Зміни потребують перепідключення VPN.',
                      'Only servers with verified Klyx Shield. If the pre-connect health check fails, regular DNS is selected. DNS failure during an active session does not automatically switch resolvers. Reconnect VPN to apply changes.',
                      'Только серверы с подтверждённым Klyx Shield. При ошибке проверки перед подключением используется обычный DNS. Если DNS откажет во время сеанса, переключения не произойдёт. Для изменений нужно переподключить VPN.',
                      'Tylko serwery z potwierdzonym Klyx Shield. Błąd kontroli przed połączeniem oznacza zwykły DNS. Awaria DNS podczas sesji nie przełącza resolvera automatycznie. Zmiany wymagają ponownego połączenia VPN.',
                      'Alleen servers met geverifieerde Klyx Shield. Als de controle voor verbinding faalt, wordt gewone DNS gekozen. DNS-storing tijdens een sessie schakelt niet automatisch over. Verbind VPN opnieuw om wijzigingen toe te passen.',
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                const SizedBox(height: 6),
                if (!widget.compact)
                  Text(
                    tr(
                      context,
                      'Важливо: захищений DNS у браузері або DNS-over-HTTPS можуть обходити Klyx Shield.',
                      'Important: browser Secure DNS and DNS-over-HTTPS may bypass Klyx Shield.',
                      'Важно: защищённый DNS браузера и DNS-over-HTTPS могут обходить Klyx Shield.',
                      'Ważne: bezpieczny DNS w przeglądarce i DNS-over-HTTPS mogą omijać Klyx Shield.',
                      'Let op: beveiligde browser-DNS en DNS-over-HTTPS kunnen Klyx Shield omzeilen.',
                    ),
                    style: const TextStyle(fontSize: 11),
                  ),
                const SizedBox(height: 6),
                if (!widget.compact)
                  Text(
                    tr(
                      context,
                      'Увага: поточний VPN-тунель підтримує лише IPv4. Захист IPv6 і відсутність DNS-витоків ще не підтверджені.',
                      'Warning: the current VPN tunnel is IPv4-only. IPv6 protection and DNS leak prevention are not yet verified.',
                      'Внимание: текущий VPN-туннель поддерживает только IPv4. Защита IPv6 и отсутствие утечек DNS пока не подтверждены.',
                      'Uwaga: tunel VPN obsługuje tylko IPv4. Ochrona IPv6 i brak wycieków DNS nie są jeszcze potwierdzone.',
                      'Let op: de VPN-tunnel ondersteunt alleen IPv4. IPv6-bescherming en het voorkomen van DNS-lekken zijn nog niet geverifieerd.',
                    ),
                    style: const TextStyle(fontSize: 11),
                  ),
              ],
            ),
          ),
        );
}
