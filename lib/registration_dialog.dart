// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_l10n.dart';
import 'klyx_theme.dart';

class RegistrationCredentials {
  const RegistrationCredentials(this.email, this.password);
  final String email;
  final String password;
}

/// Passwords are not stored: the server hashes them and returns a client ID.
Future<RegistrationCredentials?> showKlyxRegistrationDialog(
  BuildContext context,
) => showDialog<RegistrationCredentials>(
  context: context,
  builder: (dialogContext) => const _RegistrationDialog(),
);

class _RegistrationDialog extends StatefulWidget {
  const _RegistrationDialog();

  @override
  State<_RegistrationDialog> createState() => _RegistrationDialogState();
}

class _RegistrationDialogState extends State<_RegistrationDialog> {
  final email = TextEditingController();
  final password = TextEditingController();
  final repeated = TextEditingController();
  final key = GlobalKey<FormState>();
  bool hidePassword = true;

  String tr(String original) =>
      LanguageSettings.translate(Localizations.localeOf(context), original);

  @override
  void dispose() {
    // Dispose after Flutter unmounts the text fields, not immediately after
    // Navigator.pop; otherwise TextFormField rebuilds with disposed controllers.
    email.dispose();
    password.dispose();
    repeated.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Row(
      children: [
        Icon(
          Icons.person_add_alt_1_rounded,
          color: KlyxPalette.of(context).accent,
        ),
        const SizedBox(width: 9),
        const Expanded(
          child: AppText(
            'Реєстрація KlyxVPN',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
    content: SizedBox(
      width: 385,
      child: SingleChildScrollView(
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                'Вкажи email і придумай пароль. Система автоматично '
                'присвоїть тобі особистий ID клієнта.',
                style: TextStyle(
                  fontSize: 14,
                  color: KlyxPalette.of(context).muted,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.mail_outline),
                  labelText: tr('Електронна пошта'),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.length > 254 ||
                      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value)) {
                    return tr('Введи коректну електронну пошту');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: password,
                obscureText: hidePassword,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  labelText: tr('Пароль (від 12 символів)'),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => hidePassword = !hidePassword),
                  ),
                ),
                validator: (v) =>
                    (v ?? '').length < 12 || (v ?? '').length > 128
                    ? tr('Пароль має містити 12–128 символів')
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: repeated,
                obscureText: hidePassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.check_circle_outline),
                  labelText: tr('Повтори пароль'),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    v != password.text ? tr('Паролі не збігаються') : null,
              ),
              const SizedBox(height: 10),
              AppText(
                'Акаунт активується автоматично. Для нового email '
                'доступні стартові 30 днів VPN за 0 грн (один раз на '
                'акаунт). Відновлення пароля — через код на email.',
                style: TextStyle(
                  fontSize: 14,
                  color: KlyxPalette.of(context).muted,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Скасувати'),
      ),
      FilledButton(
        onPressed: () {
          if (key.currentState?.validate() != true) return;
          Navigator.pop(
            context,
            RegistrationCredentials(email.text.trim(), password.text),
          );
        },
        child: const AppText('Створити акаунт'),
      ),
    ],
  );
}
