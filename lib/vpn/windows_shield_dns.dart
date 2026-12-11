import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Restores a journal left by earlier builds with system-wide Shield.
Future<void> recoverLegacyShieldDns() async {
  final local = Platform.environment['LOCALAPPDATA'];
  if (!Platform.isWindows || local == null || local.isEmpty) return;
  final state = '$local\\KlyxVPN\\ShieldDns';
  if (!await File('$state\\dns.json').exists()) return;

  final source = await rootBundle.loadString('assets/shield-dns.ps1');
  final command = base64Encode([
    for (final code in source.codeUnits) ...[code & 255, code >> 8],
  ]);
  final root = Platform.environment['SystemRoot'] ?? r'C:\Windows';
  final result = await Process.run(
    '$root\\System32\\WindowsPowerShell\\v1.0\\powershell.exe',
    ['-NoLogo', '-NoProfile', '-NonInteractive', '-EncodedCommand', command],
    environment: {'KLYX_SHIELD_STATE': state},
    stdoutEncoding: const Utf8Codec(allowMalformed: true),
    stderrEncoding: const Utf8Codec(allowMalformed: true),
  ).timeout(const Duration(seconds: 35));
  if (result.exitCode != 0 ||
      !result.stdout.toString().split(RegExp(r'\s+')).contains('RESTORED')) {
    throw StateError('Windows DNS restoration is pending');
  }
}
