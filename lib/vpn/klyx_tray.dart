import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../app_l10n.dart';

/// Controls exactly one KlyxVPN tray icon per running Windows instance.
/// The native Windows runner rejects additional instances before Flutter starts.
class KlyxTray with TrayListener, WindowListener {
  KlyxTray._();
  static final KlyxTray instance = KlyxTray._();

  bool initialized = false;
  bool _shuttingDown = false;
  bool _connectionActionRunning = false;
  bool _connected = false;
  bool _verified = false;
  File? _iconFile;

  Future<void> Function()? toggleConnection;
  Future<void> Function()? openSettings;
  Future<void> Function()? beforeQuit;

  String _message(String original) => LanguageSettings.translate(
    LanguageSettings.locale ??
        WidgetsBinding.instance.platformDispatcher.locale,
    original,
  );

  Future<void> initialize() async {
    if (!Platform.isWindows || initialized || _shuttingDown) return;
    final iconData = await rootBundle.load('assets/icons/app_icon.ico');
    final icon = File('${Directory.systemTemp.path}\\klyxvpn_tray_$pid.ico');
    await icon.writeAsBytes(iconData.buffer.asUint8List(), flush: true);
    _iconFile = icon;

    try {
      await trayManager.setIcon(icon.path);
      await windowManager.ensureInitialized();
      await windowManager.setPreventClose(true);
      windowManager.addListener(this);
      trayManager.addListener(this);
    } catch (_) {
      await windowManager.setPreventClose(false).catchError((Object _) {});
      await trayManager.destroy().catchError((Object _) {});
      rethrow;
    }
    initialized = true;
    LanguageSettings.selected.addListener(refreshMenu);
    await _updateMenu();
  }

  void refreshMenu() {
    if (initialized && !_shuttingDown) unawaited(_updateMenu());
  }

  void updateStatus(bool connected, {required bool verified}) {
    if (!initialized ||
        _shuttingDown ||
        (_connected == connected && _verified == verified)) {
      return;
    }
    _connected = connected;
    _verified = verified;
    unawaited(_updateMenu());
  }

  Future<void> _updateMenu() async {
    if (!initialized || _shuttingDown) return;
    final status = _verified
        ? 'VPN ПІДКЛЮЧЕНО'
        : _connected
        ? 'ОЧІКУЄМО HANDSHAKE'
        : 'VPN ВІДКЛЮЧЕНО';
    try {
      await trayManager.setToolTip('KlyxVPN • ${_message(status)}');
      await trayManager.setContextMenu(
        Menu(
          items: [
            MenuItem(key: 'show', label: _message('Відкрити KlyxVPN')),
            MenuItem(key: 'settings', label: _message('Налаштування')),
            MenuItem.separator(),
            MenuItem(
              key: 'toggle',
              label: _message(_connected ? 'Відключити' : 'Підключити'),
            ),
            MenuItem.separator(),
            MenuItem(key: 'quit', label: _message('Вийти з програми')),
          ],
        ),
      );
    } catch (_) {
      // Explorer may restart independently; keep the app stable.
    }
  }

  Future<void> showWindow() async {
    if (_shuttingDown) return;
    await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _performToggle() async {
    if (_connectionActionRunning || _shuttingDown) return;
    final action = toggleConnection;
    if (action == null) return;
    _connectionActionRunning = true;
    try {
      await action();
    } catch (_) {
      await showWindow();
    } finally {
      _connectionActionRunning = false;
      await _updateMenu();
    }
  }

  Future<void> _openSettings() async {
    if (_shuttingDown) return;
    await showWindow();
    await openSettings?.call();
  }

  @override
  void onTrayIconMouseDown() => unawaited(showWindow());

  @override
  void onTrayIconRightMouseDown() {
    if (!_shuttingDown) unawaited(trayManager.popUpContextMenu());
  }

  @override
  void onWindowClose() {
    if (!_shuttingDown) unawaited(windowManager.hide());
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        unawaited(showWindow());
      case 'settings':
        unawaited(_openSettings());
      case 'toggle':
        unawaited(_performToggle());
      case 'quit':
        unawaited(quit());
    }
  }

  /// An explicit Exit must terminate the process, not merely hide its window.
  /// WireGuard is an independent Windows service and is not silently stopped.
  Future<void> quit() async {
    if (_shuttingDown) return;
    _shuttingDown = true;
    try {
      await beforeQuit?.call();
    } catch (_) {
      // The independent DNS helper also handles process termination.
    }
    toggleConnection = null;
    openSettings = null;
    LanguageSettings.selected.removeListener(refreshMenu);
    trayManager.removeListener(this);
    windowManager.removeListener(this);

    try {
      await trayManager.destroy().timeout(const Duration(seconds: 3));
    } catch (_) {
      // Continue shutdown even if Windows Explorer is unavailable.
    }
    try {
      final icon = _iconFile;
      if (icon != null && await icon.exists()) await icon.delete();
    } catch (_) {}
    try {
      await windowManager
          .setPreventClose(false)
          .timeout(const Duration(seconds: 3));
      await windowManager.destroy().timeout(const Duration(seconds: 3));
    } catch (_) {}
    // windowManager.destroy normally quits the native message loop.
    // This fallback also ends the process when a plugin fails to close it.
    exit(0);
  }
}
