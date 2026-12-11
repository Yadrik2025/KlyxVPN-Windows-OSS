import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'native runner prevents a second Classic instance before Flutter starts',
    () {
      final source = File('windows/runner/main.cpp').readAsStringSync();
      expect(source, contains('CreateMutexW('));
      expect(source, contains('ERROR_ALREADY_EXISTS'));
      expect(source, contains('ActivateExistingWindow();'));
      expect(
        source.indexOf('CreateMutexW('),
        lessThan(source.indexOf('flutter::DartProject project')),
      );
    },
  );

  test(
    'tray includes Settings, toggle and Exit, and fully destroys its icon',
    () {
      final source = File('lib/vpn/klyx_tray.dart').readAsStringSync();
      expect(source, contains("key: 'settings'"));
      expect(source, contains("key: 'toggle'"));
      expect(source, contains("key: 'quit'"));
      expect(source, contains('openSettings?.call()'));
      expect(source, contains('trayManager.destroy()'));
      expect(source, contains('windowManager.destroy()'));
      expect(source, contains('exit(0);'));
      expect(source, contains('void onWindowClose()'));
      expect(source, contains('windowManager.hide()'));
    },
  );

  test('settings menu is wired to the existing KlyxVPN Settings page', () {
    final app = File('lib/main.dart').readAsStringSync();
    expect(app, contains('KlyxTray.instance.openSettings = () async'));
    expect(app, contains('_navigate(3);'));
  });

  test('installer checks for old clients and active VPN before cleanup', () {
    final installer = File('installer/KlyxVPN-Setup.nsi').readAsStringSync();
    final cleanup = File('installer/Close-LegacyClients.ps1')
        .readAsStringSync();
    expect(installer, contains('Close-LegacyClients.ps1'));
    expect(installer, contains('MB_YESNO'));
    expect(cleanup, contains("WireGuardTunnel\$KlyxVPN"));
    expect(cleanup, contains("if (\$active) { exit 44 }"));
    expect(cleanup, contains('Stop-Process -Id'));
  });
}
