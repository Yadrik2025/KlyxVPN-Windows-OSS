// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(const KlyxDemoApp());

class KlyxDemoApp extends StatelessWidget {
  const KlyxDemoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'KlyxVPN • New Design Demo',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xff04112b),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff00cefa),
        brightness: Brightness.dark,
        surface: const Color(0xff0a2445),
      ),
    ),
    home: const DemoHome(),
  );
}

class DemoHome extends StatefulWidget {
  const DemoHome({super.key});
  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  static const cyan = Color(0xff00dafa);
  static const blue = Color(0xff0967f5);
  static const muted = Color(0xff9bb6d8);
  static const edge = Color(0xff245a90);
  int page = 0;
  String location = 'Автовибір';
  bool simulatedOn = false;
  bool showDiagnostics = true;

  BoxDecoration surface({bool active = false}) => BoxDecoration(
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: active ? cyan : edge),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xff113761), Color(0xff071b39)],
    ),
    boxShadow: const [
      BoxShadow(color: Color(0x33007cff), blurRadius: 22, offset: Offset(0, 9)),
    ],
  );

  Widget mark({double size = 45}) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.shield_rounded, color: cyan, size: size),
        Icon(Icons.bolt_rounded, color: Colors.white, size: size * .55),
      ],
    ),
  );

  Widget nav(IconData icon, String name, int index) {
    final active = page == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: active ? blue : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => page = index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: active ? Border.all(color: cyan, width: 1.2) : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: active ? Colors.white : const Color(0xff8ce8ff),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget sidebar() => Container(
    width: 245,
    decoration: const BoxDecoration(
      border: Border(right: BorderSide(color: edge)),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff092e56), Color(0xff020d22)],
      ),
    ),
    padding: const EdgeInsets.fromLTRB(18, 28, 18, 23),
    child: Column(
      children: [
        mark(size: 70),
        const SizedBox(height: 10),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Klyx',
                style: TextStyle(color: Colors.white),
              ),
              TextSpan(
                text: 'VPN',
                style: TextStyle(color: cyan),
              ),
            ],
          ),
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
        ),
        const Text(
          'Windows Desktop',
          style: TextStyle(color: muted, fontSize: 13),
        ),
        const SizedBox(height: 44),
        nav(Icons.power_settings_new, 'Підключення', 0),
        nav(Icons.public, 'VPN-локації', 1),
        nav(Icons.person_outline, 'Мій акаунт', 2),
        nav(Icons.tune, 'Налаштування', 3),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xff0c3054),
            border: Border.all(color: edge),
          ),
          child: const Row(
            children: [
              Icon(Icons.science_outlined, color: cyan, size: 19),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'NEW DESIGN • DEMO',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget primaryButton(
    String text,
    VoidCallback action, {
    IconData icon = Icons.arrow_forward,
  }) => FilledButton.icon(
    onPressed: action,
    icon: Icon(icon),
    label: Text(text),
    style: FilledButton.styleFrom(
      backgroundColor: blue,
      foregroundColor: Colors.white,
      minimumSize: const Size(200, 47),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
  );

  Widget connectionPanel() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 24),
    decoration: surface(),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: simulatedOn
                ? const Color(0xff164b4d)
                : const Color(0xff3e2b44),
            border: Border.all(
              color: simulatedOn
                  ? const Color(0xff2bdca9)
                  : const Color(0xff97586c),
            ),
          ),
          child: Text(
            simulatedOn ? 'ДЕМО: ПІДКЛЮЧЕНО' : 'VPN ВІДКЛЮЧЕНО',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: simulatedOn
                  ? const Color(0xff75f2ce)
                  : const Color(0xffffb4be),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Tooltip(
          message: 'Показати інший дизайн стану (VPN не вмикається)',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => setState(() => simulatedOn = !simulatedOn),
            child: Container(
              width: 155,
              height: 155,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: cyan, width: 3),
                gradient: const LinearGradient(
                  colors: [Color(0xff1d5fa7), Color(0xff061a3b)],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x6000b9ff),
                    blurRadius: 35,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Icon(
                simulatedOn ? Icons.check_rounded : Icons.power_settings_new,
                size: 80,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        primaryButton(
          simulatedOn ? 'Показати відключення' : 'Показати підключення',
          () => setState(() => simulatedOn = !simulatedOn),
          icon: Icons.power_settings_new,
        ),
        const SizedBox(height: 12),
        const Text(
          'Це лише перегляд інтерфейсу — без VPN-з’єднання',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: muted),
        ),
        const SizedBox(height: 19),
        const Divider(color: edge),
        const SizedBox(height: 7),
        Row(
          children: [
            const Icon(Icons.location_on_outlined, color: cyan),
            const SizedBox(width: 9),
            const Text(
              'Локація',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            DropdownButton<String>(
              value: location,
              underline: const SizedBox.shrink(),
              dropdownColor: const Color(0xff0b2a50),
              items: const [
                DropdownMenuItem(
                  value: 'Автовибір',
                  child: Text('🌐 Автовибір'),
                ),
                DropdownMenuItem(value: 'Польща', child: Text('🇵🇱 Польща')),
                DropdownMenuItem(
                  value: 'Нідерланди',
                  child: Text('🇳🇱 Нідерланди'),
                ),
              ],
              onChanged: (value) =>
                  setState(() => location = value ?? location),
            ),
          ],
        ),
      ],
    ),
  );

  Widget statusRow(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
    margin: const EdgeInsets.only(bottom: 9),
    decoration: BoxDecoration(
      color: const Color(0x551b487a),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      children: [
        Icon(icon, color: cyan),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        const Text(
          'Не перевірено',
          style: TextStyle(color: muted, fontSize: 11),
        ),
      ],
    ),
  );

  Widget diagnostics() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: surface(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.monitor_heart_outlined, color: cyan, size: 28),
            SizedBox(width: 11),
            Text(
              'Стан системи',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
          ],
        ),
        const SizedBox(height: 19),
        statusRow(Icons.security_rounded, 'WireGuard для Windows'),
        statusRow(Icons.lan_outlined, 'VPN-служба'),
        statusRow(Icons.sync_alt_rounded, 'VPN-handshake'),
        const SizedBox(height: 13),
        const Text(
          'Статуси не імітують успішну перевірку. Реальний VPN у цьому демо вимкнено.',
          style: TextStyle(color: muted, fontSize: 12, height: 1.5),
        ),
      ],
    ),
  );

  Widget loginCard() => Container(
    padding: const EdgeInsets.all(19),
    decoration: surface(),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 26,
          backgroundColor: Color(0xff154675),
          child: Icon(Icons.person, color: cyan, size: 30),
        ),
        const SizedBox(width: 15),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ваш акаунт KlyxVPN',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
              ),
              SizedBox(height: 4),
              Text(
                'У демоверсії реальний вхід вимкнено',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 9),
        primaryButton(
          'Переглянути вхід',
          showDemoDialog,
          icon: Icons.login_rounded,
        ),
      ],
    ),
  );

  void showDemoDialog() {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('KlyxVPN • Design Demo'),
        content: const Text(
          'Це окремий прототип дизайну. Логін, паролі, мережеві параметри та VPN не використовуються.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Закрити'),
          ),
        ],
      ),
    );
  }

  Widget home() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Захищене підключення',
        style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 5),
      const Text(
        'Твої VPN-сервери в одному місці',
        style: TextStyle(fontSize: 15, color: muted),
      ),
      const SizedBox(height: 22),
      LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 690) {
            return Column(
              children: [
                connectionPanel(),
                if (showDiagnostics) ...[
                  const SizedBox(height: 15),
                  diagnostics(),
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: connectionPanel()),
              if (showDiagnostics) ...[
                const SizedBox(width: 16),
                Expanded(flex: 5, child: diagnostics()),
              ],
            ],
          );
        },
      ),
      const SizedBox(height: 20),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: const Color(0x553f2a40),
          border: Border.all(color: const Color(0xff9d566c)),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: Color(0xffffb4c2)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Режим демонстрації. Кнопка живлення не встановлює VPN-тунель.',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 17),
      loginCard(),
    ],
  );

  Widget locations() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'VPN-локації',
        style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 7),
      const Text(
        'Тестове оформлення списку серверів',
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 20),
      for (final item in const ['Автовибір', 'Польща', 'Нідерланди'])
        Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => setState(() {
                location = item;
                page = 0;
              }),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: surface(active: location == item),
                child: Row(
                  children: [
                    Icon(
                      item == 'Автовибір' ? Icons.auto_awesome : Icons.public,
                      size: 30,
                      color: cyan,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Text('Демо', style: TextStyle(color: muted)),
                    const SizedBox(width: 12),
                    Icon(
                      location == item
                          ? Icons.check_circle
                          : Icons.chevron_right,
                      color: cyan,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget accountOrSettings({required bool settings}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        settings ? 'Налаштування' : 'Мій акаунт',
        style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 20),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: surface(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              settings ? Icons.tune : Icons.account_circle,
              color: cyan,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              settings ? 'Демо-налаштування' : 'Демо-акаунт',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 9),
            const Text(
              'Реальні облікові дані не використовуються.',
              style: TextStyle(color: muted),
            ),
            if (settings)
              SwitchListTile(
                title: const Text('Показувати діагностику'),
                subtitle: const Text(
                  'Налаштування впливає лише на цю демоверсію',
                ),
                value: showDiagnostics,
                onChanged: (value) => setState(() => showDiagnostics = value),
              ),
            if (!settings) ...[
              const SizedBox(height: 15),
              primaryButton(
                'Подивитися вхід',
                showDemoDialog,
                icon: Icons.login,
              ),
            ],
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Row(
      children: [
        sidebar(),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color(0xff073367),
                  Color(0xff041a3d),
                  Color(0xff020c22),
                ],
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(27, 25, 27, 30),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.science_outlined, color: cyan, size: 18),
                          SizedBox(width: 7),
                          Text(
                            'KlyxVPN NEW DESIGN — ОКРЕМА ДЕМОВЕРСІЯ',
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                              letterSpacing: .6,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 17),
                      if (page == 0)
                        home()
                      else if (page == 1)
                        locations()
                      else
                        accountOrSettings(settings: page == 3),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
