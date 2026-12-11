// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/klyx_api.dart';
import 'app_l10n.dart';
import 'klyx_theme.dart';

/// Registered email accounts can recover their password without an old session.
/// Recovery secrets are never logged or written to disk.
Future<bool?> showKlyxPasswordRecoveryDialog(
  BuildContext context, {
  required KlyxApi api,
  String initialEmail = '',
}) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (dialogContext) =>
      _RecoveryDialog(api: api, initialEmail: initialEmail),
);

class _RecoveryDialog extends StatefulWidget {
  const _RecoveryDialog({required this.api, required this.initialEmail});

  final KlyxApi api;
  final String initialEmail;

  @override
  State<_RecoveryDialog> createState() => _RecoveryDialogState();
}

class _RecoveryDialogState extends State<_RecoveryDialog> {
  final form = GlobalKey<FormState>();
  late final TextEditingController email;
  final code = TextEditingController();
  final password = TextEditingController();
  final repeated = TextEditingController();
  bool codeRequested = false;
  bool busy = false;
  bool showPassword = false;
  String? issue;

  @override
  void initState() {
    super.initState();
    email = TextEditingController(text: widget.initialEmail.trim());
  }

  @override
  void dispose() {
    email.dispose();
    code.dispose();
    password.dispose();
    repeated.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || form.currentState?.validate() != true) return;
    setState(() {
      busy = true;
      issue = null;
    });
    try {
      if (!codeRequested) {
        await widget.api.requestPasswordReset(email.text.trim());
        if (mounted) {
          setState(() => codeRequested = true);
        }
      } else {
        await widget.api.confirmPasswordReset(
          email: email.text.trim(),
          code: code.text.trim(),
          newPassword: password.text,
        );
        if (mounted) Navigator.of(context).pop(true);
      }
    } on KlyxApiError catch (e) {
      if (!mounted) return;
      setState(() {
        issue = switch (e.status) {
          503 =>
            'Надсилання листів тимчасово недоступне. '
                'Зверніться до підтримки KlyxVPN.',
          429 => 'Забагато спроб. Зачекайте перед повторенням.',
          400 =>
            'Невірний або прострочений код. '
                'Перевірте лист або запросіть новий.',
          _ => e.message,
        };
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          issue = 'Не вдалося завершити запит. Перевірте інтернет-з’єднання.';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = KlyxPalette.of(context);
    final navy = palette.text, blue = palette.accent, muted = palette.muted;

    return Dialog(
      backgroundColor: palette.panel,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 470),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(27, 25, 27, 22),
          child: SingleChildScrollView(
            child: AutofillGroup(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 49,
                          height: 49,
                          decoration: BoxDecoration(
                            color: palette.row,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.lock_reset_rounded,
                            size: 28,
                            color: blue,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                'Відновлення пароля',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              AppText(
                                'Безпека акаунта KlyxVPN',
                                style: TextStyle(color: muted, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Закрити',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: busy ? null : () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 23),
                    Text(
                      codeRequested
                          ? 'Введіть 8-значний код із листа та задайте '
                                'новий пароль. Код дійсний 10 хвилин.'
                          : 'Вкажіть адресу, використану під час реєстрації. '
                                'Якщо акаунт існує, ми надішлемо одноразовий код.',
                      style: TextStyle(color: muted, fontSize: 15, height: 1.5),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: email,
                      enabled: !busy && !codeRequested,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(
                        labelText: 'Електронна пошта',
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        final normalized = (value ?? '').trim();
                        if (normalized.length > 254 ||
                            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(normalized)) {
                          return 'Введіть правильну email-адресу';
                        }
                        return null;
                      },
                    ),
                    if (codeRequested) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: code,
                        enabled: !busy,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(8),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Код із листа',
                          prefixIcon: const Icon(Icons.pin_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) =>
                            RegExp(r'^\d{8}$').hasMatch((value ?? '').trim())
                            ? null
                            : 'Код має містити рівно 8 цифр',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: password,
                        enabled: !busy,
                        obscureText: !showPassword,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: 'Новий пароль (від 12 символів)',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: showPassword
                                ? 'Приховати пароль'
                                : 'Показати пароль',
                            icon: Icon(
                              showPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                            onPressed: () =>
                                setState(() => showPassword = !showPassword),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) =>
                            (value ?? '').length >= 12 &&
                                (value ?? '').length <= 128
                            ? null
                            : 'Пароль має містити від 12 до 128 символів',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: repeated,
                        enabled: !busy,
                        obscureText: !showPassword,
                        decoration: InputDecoration(
                          labelText: 'Повторіть новий пароль',
                          prefixIcon: const Icon(Icons.verified_user_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) => value == password.text
                            ? null
                            : 'Паролі не збігаються',
                      ),
                    ],
                    if (issue != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: palette.dangerSurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          issue!,
                          style: TextStyle(color: palette.danger, fontSize: 14),
                        ),
                      ),
                    ],
                    const SizedBox(height: 23),
                    Row(
                      children: [
                        if (codeRequested)
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => setState(() {
                                    codeRequested = false;
                                    code.clear();
                                    password.clear();
                                    repeated.clear();
                                    issue = null;
                                  }),
                            child: const Text('Новий код'),
                          )
                        else
                          const Spacer(),
                        const SizedBox(width: 10),
                        FilledButton.icon(
                          onPressed: busy ? null : submit,
                          icon: busy
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  codeRequested
                                      ? Icons.verified_user_rounded
                                      : Icons.email_outlined,
                                ),
                          label: Text(
                            codeRequested ? 'Змінити пароль' : 'Надіслати код',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xff057af5),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 19,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Після зміни пароля потрібно повторно увійти в акаунт.',
                      style: TextStyle(color: muted, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
