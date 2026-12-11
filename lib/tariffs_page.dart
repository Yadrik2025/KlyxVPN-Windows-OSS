// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_l10n.dart';
import 'klyx_theme.dart';
import 'plan_display_name.dart';
import 'regional_pricing.dart';
import 'currency_flag.dart';

/// Plan data always comes from KlyxVPN Billing, never from a hard-coded price.
class TariffsPage extends StatefulWidget {
  const TariffsPage({
    super.key,
    required this.plans,
    required this.loggedIn,
    required this.loading,
    required this.processing,
    required this.onRefresh,
    required this.onSelect,
    required this.onRegister,
    this.subscription,
    this.livePricing = false,
    this.initialPricing,
    this.notice,
    this.error,
  });

  final List<Map<String, dynamic>> plans;
  final Map<String, dynamic>? subscription;
  final bool loggedIn;
  final bool loading;
  final bool processing;
  final VoidCallback onRefresh;
  final Future<void> Function(String) onSelect;
  final VoidCallback onRegister;
  final String? notice;
  final String? error;
  final bool livePricing;
  final RegionalPricing? initialPricing;

  static String price(Map<String, dynamic> plan) {
    final minor = plan['price_minor'];
    final currency = plan['currency']?.toString() ?? '';
    if (minor is! int || minor < 0 || currency != 'UAH') {
      return '—';
    }
    if (minor == 0) return '0 грн';
    return '${(minor / 100).toStringAsFixed(2)} ₴';
  }

  static String formatExpiry(String? raw) {
    final date = DateTime.tryParse(raw ?? '')?.toLocal();
    if (date == null) return '';
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${pad(date.day)}.${pad(date.month)}.${date.year}';
  }

  @override
  State<TariffsPage> createState() => _TariffsPageState();
}

class _TariffsPageState extends State<TariffsPage> {
  int? period;
  RegionalPricing pricing = RegionalPricing.fallback;
  List<Map<String, dynamic>> get plans => widget.plans
      .where(
        (p) =>
            !(p['price_minor'] == 0 &&
                (p['duration_days'] == 14 ||
                    (p['code']?.toString() ?? '').contains('trial'))),
      )
      .toList();
  Map<String, dynamic>? get subscription => widget.subscription;
  bool get loggedIn => widget.loggedIn;
  bool get loading => widget.loading;
  bool get processing => widget.processing;
  VoidCallback get onRefresh => widget.onRefresh;
  Future<void> Function(String) get onSelect => widget.onSelect;
  VoidCallback get onRegister => widget.onRegister;
  String? get notice => widget.notice;
  String? get error => widget.error;
  @override
  void initState() {
    super.initState();
    pricing = widget.initialPricing ?? RegionalPricing.fallback;
    if (widget.livePricing && widget.initialPricing == null) _loadCurrency();
  }

  Future<void> _loadCurrency() async {
    final next = await RegionalPricing.load();
    if (mounted) setState(() => pricing = next);
  }

  @override
  Widget build(BuildContext context) {
    final terms =
        plans
            .map((p) => p['duration_days'])
            .whereType<int>()
            .where((d) => d > 0)
            .toSet()
            .toList()
          ..sort();
    final selected = terms.contains(period)
        ? period
        : terms.contains(30)
        ? 30
        : terms.firstOrNull;
    final offers = plans.where((p) => p['duration_days'] == selected).toList();
    final palette = KlyxPalette.of(context);
    final navy = palette.text, muted = palette.muted, blue = palette.accent;
    final locale = Localizations.localeOf(context);
    final isActive = subscription?['active'] == true;
    final currentPlan = subscription?['plan'] is Map
        ? (subscription!['plan'] as Map)
        : null;
    final currentPlanId = currentPlan?['id'];
    final expiresAt = TariffsPage.formatExpiry(
      subscription?['expires_at']?.toString(),
    );
    final validUntil = LanguageSettings.translate(locale, 'Дійсний до');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12.6, vertical: 9),
          decoration: BoxDecoration(
            color: palette.row,
            border: Border.all(color: palette.border),
            borderRadius: BorderRadius.circular(14.4),
          ),
          child: Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: isActive ? palette.success : blue,
                size: 17.1,
              ),
              const SizedBox(width: 9.7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      isActive
                          ? 'Тариф активний'
                          : 'VPN потребує активного тарифу',
                      style: TextStyle(
                        color: isActive ? palette.success : navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      isActive
                          ? [
                              PlanDisplayName.title(
                                currentPlan?['title']?.toString(),
                                locale,
                                durationDays:
                                    currentPlan?['duration_days'] is int
                                    ? currentPlan!['duration_days'] as int
                                    : null,
                              ),
                              if (expiresAt.isNotEmpty)
                                '$validUntil $expiresAt',
                            ].join(' · ')
                          : 'Оберіть доступний тариф для підключення VPN.',
                      style: TextStyle(color: muted, fontSize: 12.6),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: LanguageSettings.translate(locale, 'Оновити тарифи'),
                onPressed: loading
                    ? null
                    : () {
                        onRefresh();
                        if (widget.livePricing && widget.initialPricing == null)
                          _loadCurrency();
                      },
                icon: Icon(Icons.refresh_rounded, color: blue),
              ),
            ],
          ),
        ),
        if (notice != null) ...[
          const SizedBox(height: 6.5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10.8),
            decoration: BoxDecoration(
              color: palette.row,
              borderRadius: BorderRadius.circular(10.8),
            ),
            child: AppText(
              notice!,
              style: TextStyle(color: navy, fontSize: 12.6),
            ),
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: 6.5),
          AppText(
            error!,
            style: TextStyle(color: palette.danger, fontSize: 12.6),
          ),
        ],
        const SizedBox(height: 12.2),
        if (loading && plans.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (offers.isEmpty)
          Center(
            child: AppText(
              'Тарифи ще не налаштовані у білінгу.',
              style: TextStyle(color: muted),
            ),
          )
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final term in terms)
                ChoiceChip(
                  key: ValueKey('billing_period_' + term.toString()),
                  label: Text(_termLabel(term, locale)),
                  selected: selected == term,
                  onSelected: (_) => setState(() => period = term),
                ),
              if (widget.livePricing)
                PopupMenuButton<String>(
                  key: const ValueKey('billing_currency'),
                  tooltip: _local(locale, [
                    'Валюта',
                    'Currency',
                    'Валюта',
                    'Waluta',
                    'Valuta',
                  ]),
                  color: palette.panel,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: palette.border),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 175,
                    maxWidth: 240,
                  ),
                  onSelected: (c) {
                    setState(() => pricing = pricing.choose(c));
                    pricing.persist();
                  },
                  itemBuilder: (_) => [
                    for (final c in RegionalPricing.codes)
                      PopupMenuItem<String>(
                        value: c,
                        enabled: c == 'UAH' || pricing.rates.containsKey(c),
                        child: Row(
                          children: [
                            CurrencyFlag(c),
                            const SizedBox(width: 9),
                            Text(
                              c,
                              style: TextStyle(
                                color: palette.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _symbols[c]!,
                              style: TextStyle(color: palette.muted),
                            ),
                            const Spacer(),
                            if (c == pricing.effective)
                              Icon(
                                Icons.check_rounded,
                                size: 17,
                                color: palette.success,
                              ),
                          ],
                        ),
                      ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: palette.panel,
                      border: Border.all(color: palette.border),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CurrencyFlag(pricing.effective),
                        const SizedBox(width: 8),
                        Text(
                          pricing.effective,
                          style: TextStyle(
                            color: palette.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: palette.muted,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (widget.livePricing && pricing.effective != 'UAH')
            Text(
              _local(locale, [
                'Орієнтовна ціна; оплата у гривні.',
                'Estimated price; final payment in UAH.',
                'Ориентировочная цена; оплата в гривнах.',
                'Cena orientacyjna; płatność w UAH.',
                'Geschatte prijs; betaling in UAH.',
              ]),
              style: TextStyle(color: muted, fontSize: 12),
            ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 9.9;
              final columns = ((constraints.maxWidth + gap) / (183.6 + gap))
                  .floor()
                  .clamp(1, 3)
                  .toInt();
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Column(
                children: [
                  for (var start = 0; start < offers.length; start += columns)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: start + columns < offers.length ? gap : 0,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (
                              var i = start;
                              i < offers.length && i < start + columns;
                              i++
                            ) ...[
                              if (i != start) const SizedBox(width: gap),
                              SizedBox(
                                width: width,
                                child: _planCard(
                                  context,
                                  offers[i],
                                  isActive &&
                                      currentPlanId != null &&
                                      currentPlanId == offers[i]['id'],
                                  isActive,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _planCard(
    BuildContext context,
    Map<String, dynamic> plan,
    bool current,
    bool subscriptionActive,
  ) {
    final palette = KlyxPalette.of(context);
    final navy = palette.text,
        muted = palette.muted,
        blue = palette.accent,
        border = palette.border;
    String tr(String key) =>
        LanguageSettings.translate(Localizations.localeOf(context), key);
    final locale = Localizations.localeOf(context);
    final code = plan['id']?.toString() ?? '';
    final family = (plan['code']?.toString() ?? '').split('_').first;
    final plus = family == 'plus';
    final savings = pricing.savingsPercent(plan, plans);

    final duration = plan['duration_days'];
    final freeBlocked = subscriptionActive && plan['price_minor'] == 0;
    final canChoose =
        code.isNotEmpty && !current && !freeBlocked && !processing && !loading;
    return Container(
      constraints: const BoxConstraints(minHeight: 250),
      padding: const EdgeInsets.all(12.6),
      decoration: BoxDecoration(
        color: palette.panel,
        border: Border.all(
          color: current || plus ? blue : border,
          width: current || plus ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(17.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            switch (family) {
              'premium' => Icons.workspace_premium_outlined,
              'plus' => Icons.verified_user_outlined,
              _ => Icons.shield_outlined,
            },
            color: blue,
            size: 20.7,
          ),
          const SizedBox(height: 6.5),
          Text(
            PlanDisplayName.title(
              plan['title']?.toString(),
              Localizations.localeOf(context),
              durationDays: duration is int ? duration : null,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4.9),
          Text(
            duration is int
                ? PlanDisplayName.duration(
                    duration,
                    Localizations.localeOf(context),
                  )
                : '—',
            style: TextStyle(color: muted, fontSize: 12.6),
          ),
          if (savings != null) ...[
            const SizedBox(height: 5),
            Text(
              _local(locale, [
                'Економія $savings%',
                'Save $savings%',
                'Экономия $savings%',
                'Oszczędzasz $savings%',
                'Bespaar $savings%',
              ]),
              style: TextStyle(
                color: palette.success,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (plan['price_minor'] == 0) ...[
            const SizedBox(height: 4.9),
            AppText(
              'Один раз на акаунт',
              style: TextStyle(color: muted, fontSize: 12.6),
            ),
          ],
          if (plan['device_limit'] is int) ...[
            const SizedBox(height: 4.9),
            Text(
              '${tr('До')} ${plan['device_limit']} ${tr('пристроїв')}',
              style: TextStyle(color: muted, fontSize: 12.6),
            ),
          ],
          if (plan['speed_limit_enabled'] == true &&
              plan['download_mbps'] is int &&
              plan['upload_mbps'] is int) ...[
            const SizedBox(height: 4.9),
            Text(
              '↓ ${plan['download_mbps']} / ↑ ${plan['upload_mbps']} ${tr('Мбіт/с')}',
              style: TextStyle(color: muted, fontSize: 12.6),
            ),
          ],
          if (plan['planned_features'] is List)
            for (final feature in [
              'shield',
              'priority_support',
              'premium_locations',
            ])
              if ((plan['planned_features'] as List).contains(feature))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '✓ ' +
                        (switch (feature) {
                          'shield' => 'Klyx Shield',
                          'priority_support' => _local(locale, [
                            'Пріоритетна підтримка',
                            'Priority support',
                            'Приоритетная поддержка',
                            'Priorytetowe wsparcie',
                            'Prioritaire ondersteuning',
                          ]),
                          _ => _local(locale, [
                            'Premium-локації',
                            'Premium locations',
                            'Premium-локации',
                            'Lokalizacje Premium',
                            'Premium-locaties',
                          ]),
                        }),
                    style: TextStyle(color: palette.success, fontSize: 12),
                  ),
                ),
          const Spacer(),
          const SizedBox(height: 8.9),
          Text(
            widget.livePricing
                ? (pricing.format(plan) ?? TariffsPage.price(plan))
                : TariffsPage.price(plan),
            style: TextStyle(
              color: navy,
              fontSize: 23.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8.9),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: canChoose
                  ? () {
                      if (!loggedIn) {
                        onRegister();
                      } else {
                        onSelect(code);
                      }
                    }
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xff057af5),
                foregroundColor: Colors.white,
                disabledBackgroundColor: palette.row,
                disabledForegroundColor: current ? palette.success : muted,
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.8),
                ),
              ),
              child: AppText(
                current
                    ? 'Поточний тариф'
                    : freeBlocked
                    ? 'Недоступно'
                    : !loggedIn
                    ? 'Обрати тариф'
                    : plan['price_minor'] == 0
                    ? 'Активувати безкоштовно'
                    : 'Перейти до оплати',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _symbols = {'UAH': '₴', 'USD': r'$', 'PLN': 'zł', 'EUR': '€', 'GBP': '£'};
String _local(Locale locale, List<String> values) =>
    values[switch (locale.languageCode) {
      'uk' => 0,
      'ru' => 2,
      'pl' => 3,
      'nl' => 4,
      _ => 1,
    }];
String _termLabel(int days, Locale locale) => switch (days) {
  30 => _local(locale, [
    '1 місяць',
    '1 month',
    '1 месяц',
    '1 miesiąc',
    '1 maand',
  ]),
  90 => _local(locale, [
    '3 місяці',
    '3 months',
    '3 месяца',
    '3 miesiące',
    '3 maanden',
  ]),
  365 => _local(locale, [
    '12 місяців',
    '12 months',
    '12 месяцев',
    '12 miesięcy',
    '12 maanden',
  ]),
  _ => PlanDisplayName.duration(days, locale),
};
