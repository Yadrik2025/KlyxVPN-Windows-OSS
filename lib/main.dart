import 'dart:async';
import 'dart:convert';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'klyx_design_waves.dart';
import 'klyx_pastel_background.dart';
import 'pastel_translation.dart';
import 'compact_navigation_labels.dart';
import 'klyx_theme.dart';
import 'klyx_shield_card.dart';

import 'vpn/connection_quality.dart';

import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/klyx_api.dart';
import 'api/managed_release.dart';
import 'app_l10n.dart';
import 'tariffs_page.dart';
import 'registration_dialog.dart';
import 'password_recovery_dialog.dart';
import 'vpn/windows_wireguard.dart';
import 'vpn/multihop_profile.dart';
import 'vpn/klyx_shield_dns.dart';
import 'vpn/windows_shield_dns.dart';
import 'vpn/reconnect_policy.dart';
import 'vpn/tunnel_diagnostics.dart';
import 'vpn/node_latency.dart';
import 'vpn/location_search.dart';
import 'vpn/node_access.dart';
import 'vpn/country_flag.dart';
import 'vpn/klyx_tray.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LanguageSettings.load();
  await KlyxThemeSettings.load();
  runApp(const KlyxWindowsApp());
  // Delay tray initialization until the first Flutter frame is visible.
  // Initializing window_manager before runApp can leave the native window minimized.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await KlyxTray.instance.initialize();
    } catch (e) {
      debugPrint('System tray unavailable: $e');
    }
  });
}

class KlyxWindowsApp extends StatelessWidget {
  const KlyxWindowsApp({super.key});
  static const blue = Color(0xff057af5);
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: LanguageSettings.selected,
    builder: (context, selection, child) => ValueListenableBuilder<ThemeMode>(
      valueListenable: KlyxThemeSettings.selected,
      builder: (context, mode, child) => MaterialApp(
        locale: LanguageSettings.locale,
        supportedLocales: LanguageSettings.supported,
        // ignore: deprecated_member_use
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        title: 'KlyxVPN',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: mode,
        home: const KlyxHome(),
      ),
    ),
  );
  static ThemeData buildTheme(Brightness brightness) {
    final p = KlyxPalette(brightness == Brightness.dark);
    return ThemeData(
      fontFamily: 'Manrope',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 25.2, fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(fontSize: 21.6, fontWeight: FontWeight.w800),
        headlineSmall: TextStyle(fontSize: 18.9, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontSize: 17.1, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 15.3, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: 14.4, height: 1.38),
        bodyMedium: TextStyle(fontSize: 13.5, height: 1.38),
        bodySmall: TextStyle(fontSize: 12.6, height: 1.4),
        labelLarge: TextStyle(fontSize: 14.4, fontWeight: FontWeight.w600),
        labelMedium: TextStyle(fontSize: 12.6, fontWeight: FontWeight.w600),
        labelSmall: TextStyle(fontSize: 12.6, fontWeight: FontWeight.w500),
      ),
      // A single Manrope button system across connection, locations,
      // account, tariffs, settings and every Material dialog.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(128, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10.8),
          backgroundColor: const Color(0xff057af5),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xffb4c6d5),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11.7),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(128, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16.2, vertical: 10.8),
          foregroundColor: p.accent,
          backgroundColor: p.panel,
          side: BorderSide(color: p.border, width: 1.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11.7),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(80, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12.6, vertical: 9),
          foregroundColor: p.accent,
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12.6,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.row,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13.5,
          vertical: 12.6,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.8),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.8),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.8),
          borderSide: const BorderSide(color: Color(0xff007ad9), width: 1.6),
        ),
        labelStyle: const TextStyle(fontSize: 12.6),
      ),
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: p.background,
      dialogTheme: DialogThemeData(backgroundColor: p.panel),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff007dff),
        primary: p.accent,
        surface: p.panel,
        brightness: brightness,
      ),
    );
  }
}

class KlyxHome extends StatefulWidget {
  const KlyxHome({super.key, this.api, this.vpn});

  // Optional test seams; production always creates the real API and WireGuard.
  final KlyxApi? api;
  final WindowsWireGuard? vpn;

  @override
  State<KlyxHome> createState() => _KlyxHomeState();
}

class _KlyxHomeState extends State<KlyxHome> {
  late final KlyxApi api = widget.api ?? KlyxApi();
  late final WindowsWireGuard vpn = widget.vpn ?? WindowsWireGuard();
  List<Map<String, dynamic>> nodes = [];
  String locationSearch = '';
  Map<String, dynamic>? accountData;
  Map<String, dynamic>? billingStatus;
  List<Map<String, dynamic>> tariffPlans = [];
  List<Map<String, dynamic>> userInvoices = [];
  String? tariffNotice;
  String? tariffError;
  bool tariffsLoading = false;
  bool subscriptionRequired = false;
  Map<String, int> serverLatencies = {};
  bool latencyPolling = false;
  int nodeListVersion = 0;
  DateTime? latenciesUpdatedAt;
  bool autoReconnect = false;
  bool desiredConnected = false;
  final reconnectPolicy = ReconnectPolicy();
  final tunnelWatchdog = TunnelWatchdog();
  TunnelHealth tunnelHealth = TunnelHealth.stopped;
  VpnDiagnosticLog? get diagnostic =>
      widget.vpn == null ? VpnDiagnosticLog.local : null;

  void _observeTunnel(bool running, bool verified) {
    final health = tunnelWatchdog.observe(
      running,
      verified ? HandshakeState.healthy : vpn.lastHandshakeState,
      DateTime.now(),
    );
    if (health == tunnelHealth) return;
    tunnelHealth = health;
    diagnostic?.record(switch (health) {
      TunnelHealth.stopped => VpnEvent.tunnelStopped,
      TunnelHealth.checking => VpnEvent.tunnelChecking,
      TunnelHealth.unavailable => VpnEvent.tunnelUnavailable,
      TunnelHealth.stalled => VpnEvent.tunnelStalled,
      TunnelHealth.healthy => VpnEvent.tunnelHealthy,
    });
  }

  String? reconnectNodeId;
  bool initialized = false;
  bool serviceStateUnknown = false;
  int operationEpoch = 0;
  String? nodeId;
  int currentPage = 0;
  // Logical client pixels, not physical screen pixels (DPI independent).
  static const double _menuExpandWidth = 760;
  bool? _compactMenuExpanded;
  int? _menuWidthBand;
  String? error;
  bool busy = false;
  bool connected = false;
  bool multiHop = false;
  bool handshakeVerified = false;
  String? sessionDns;
  bool loggedIn = false;
  bool shieldAllowed = false;
  bool shieldAccessPending = false;

  // UI access is the last explicit account decision, not node readiness.
  // An unknown response keeps the previously visible card in a disabled
  // verification state. It never authorizes selecting the protected DNS.
  void _applyShieldAccess(bool? decision) {
    if (decision != null) shieldAllowed = decision;
    shieldAccessPending = decision == null && shieldAllowed;
  }

  bool? _nodeShieldAccess(List<Map<String, dynamic>> values) {
    final decisions = values.map((n) => n['shield_allowed']).whereType<bool>();
    if (decisions.contains(false)) return false;
    return decisions.contains(true) ? true : null;
  }

  bool _shieldDenied(KlyxApiError e) =>
      const [401, 402, 403, 410, 423].contains(e.status);
  bool _shieldRefreshRunning = false;
  DateTime? _shieldLastCheck;
  Future<void> _refreshShieldAccess({bool force = false}) async {
    if (!mounted || busy || _shieldRefreshRunning) return;
    if (!loggedIn) {
      if (shieldAllowed || shieldAccessPending) {
        setState(() {
          _applyShieldAccess(false);
        });
      }
      return;
    }
    final now = DateTime.now();
    if (!force &&
        _shieldLastCheck != null &&
        now.difference(_shieldLastCheck!) < const Duration(minutes: 1)) {
      return;
    }
    _shieldLastCheck = now;
    _shieldRefreshRunning = true;
    final epoch = operationEpoch;
    bool? allowed;
    try {
      final billing = await api.billingMe();
      final value = billing['shield_allowed'];
      if (value is bool) allowed = value;
    } on KlyxApiError catch (e) {
      if (_shieldDenied(e)) allowed = false;
    } catch (_) {
      // Unknown is not a negative entitlement decision.
    } finally {
      _shieldRefreshRunning = false;
      if (mounted && loggedIn && epoch == operationEpoch && !busy) {
        setState(() {
          _applyShieldAccess(allowed);
        });
      } else {
        _shieldLastCheck = null;
      }
    }
  }

  bool installationPending = false;
  String? installationLookupCode;
  bool wireguardInstalled = false;
  bool administrator = false;
  bool polling = false;
  ({int received, int sent})? transfer;
  DateTime? transferAt;
  double downloadRate = 0;
  double uploadRate = 0;
  DateTime? connectedSince;
  String? vpnIpAddress;
  Timer? timer;
  Timer? latencyTimer;
  Timer? clockTimer;
  final elapsedTick = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    KlyxTray.instance.toggleConnection = () async {
      await _toggle();
      if (error != null) await KlyxTray.instance.showWindow();
    };
    KlyxTray.instance.openSettings = () async {
      if (!mounted) return;
      _navigate(3);
    };
    _initialize();
    timer = Timer.periodic(const Duration(seconds: 8), (_) => _poll());
    latencyTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(_refreshLatencies()),
    );
    clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && connected && connectedSince != null && currentPage == 0) {
        elapsedTick.value++;
      }
    });
  }

  Future<bool> _shieldRequestedSafely() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(KlyxShieldCard.preferenceKey) ?? false;
    } catch (_) {
      // A preference read failure must never block normal VPN connectivity.
      return false;
    }
  }

  Future<void> _initialize() async {
    if (widget.vpn == null && Platform.isWindows) {
      try {
        await recoverLegacyShieldDns();
      } catch (_) {
        if (mounted) {
          setState(
            () => error =
                'Не вдалося відновити попередні налаштування DNS Windows.',
          );
        }
      }
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      autoReconnect = prefs.getBool('klyx.auto_reconnect.v1') ?? false;
      multiHop = prefs.getBool(MultiHopProfile.preferenceKey) ?? false;
      installationPending =
          prefs.getBool('klyx.installation_pending.v1') ?? false;
      desiredConnected = prefs.getBool('klyx.desired_connected.v1') ?? false;
      reconnectNodeId = prefs.getString('klyx.reconnect_node.v1');
      if (desiredConnected && reconnectNodeId == null) desiredConnected = false;
      if (desiredConnected) nodeId = reconnectNodeId;
      loggedIn = await api.hasSession;
      installationLookupCode = await api.installationLookupCode;
      final erased = await api.accountErased;
      if (erased || !loggedIn) await _persistDesired(false);
      if (erased) {
        installationPending = false;
      } else if (!loggedIn && await api.hasInstallationProfile) {
        // A previous version may already have created an inactive profile.
        // Re-use it, rather than registering a second installation.
        installationPending = true;
      }
      // Show saved account state immediately; checking Windows services and
      // WireGuard can take seconds and must not obscure approval information.
      if (mounted) setState(() {});
      connected = await vpn.isConnected();
      handshakeVerified = connected && await vpn.hasRecentHandshake();
      _observeTunnel(connected, handshakeVerified);
      if (connected) {
        await _restoreTunnelDetails();
        await _updateTransfer();
      }
      await _checkRequirements();
      if (loggedIn) await _loadNodes();
    } catch (_) {
      handshakeVerified = false;
      serviceStateUnknown = true;
      error = 'Не вдалося відновити VPN-сеанс.';
    } finally {
      initialized = true;
    }
    if (mounted) setState(() {});
    KlyxTray.instance.updateStatus(connected, verified: handshakeVerified);
  }

  Future<void> _checkRequirements() async {
    var installed = false;
    var admin = false;
    try {
      await vpn.checkInstalled();
      installed = true;
    } catch (_) {}
    try {
      await vpn.checkAdministrator();
      admin = true;
    } catch (_) {}
    if (mounted) {
      setState(() {
        wireguardInstalled = installed;
        administrator = admin;
      });
    }
  }

  /// User-initiated UAC elevation. Never elevate silently or transmit tokens.
  Future<void> _restartAsAdministrator() async {
    if (!Platform.isWindows || administrator || busy) return;
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const AppText('Запустити від адміністратора?'),
        content: const AppText(
          'Для створення VPN-тунелю WireGuard Windows потрібне підтвердження '
          'адміністратора (UAC). Після підтвердження KlyxVPN перезапуститься. '
          'Якщо використовується інший обліковий запис Windows, '
          'може знадобитися повторний вхід у KlyxVPN.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const AppText('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const AppText('Перезапустити'),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      // Encode the absolute executable path to avoid PowerShell injection.
      final encoded = base64Encode(utf8.encode(Platform.resolvedExecutable));
      final script =
          r"$ErrorActionPreference = 'Stop';"
          r"$path = [System.Text.Encoding]::UTF8.GetString("
          "[System.Convert]::FromBase64String('$encoded'));"
          r"Start-Process -FilePath $path -Verb RunAs";
      final result = await Process.run('powershell.exe', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        script,
      ], runInShell: false).timeout(const Duration(seconds: 45));
      if (result.exitCode != 0) {
        throw StateError('Windows відхилила або скасувала запит UAC.');
      }
      // New elevated window has been launched. Do not leave duplicate trays.
      exit(0);
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Не вдалося запустити KlyxVPN від адміністратора. '
              'Перевір запит Windows UAC або запусти ярлик від адміністратора.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _poll() async {
    if (!mounted || !initialized || busy || polling) return;
    unawaited(_refreshShieldAccess());
    final epoch = operationEpoch;
    bool current() => mounted && !busy && epoch == operationEpoch;
    polling = true;
    try {
      final serviceRunning = await vpn.isConnected();
      if (!current()) return;
      final verified = serviceRunning && await vpn.hasRecentHandshake();
      if (!current()) return;
      if (serviceRunning) {
        if (connectedSince == null || vpnIpAddress == null) {
          await _restoreTunnelDetails(epoch: epoch);
        }
        if (!current()) return;
        await _updateTransfer(epoch: epoch);
      } else {
        sessionDns = null;
        transfer = null;
        transferAt = null;
        connectedSince = null;
        vpnIpAddress = null;
        downloadRate = 0;
        uploadRate = 0;
      }
      if (!current()) return;
      setState(() {
        connected = serviceRunning;
        handshakeVerified = verified;
        _observeTunnel(serviceRunning, verified);
        serviceStateUnknown = false;
        if (verified) reconnectPolicy.reset();
      });
      KlyxTray.instance.updateStatus(serviceRunning, verified: verified);
    } catch (_) {
      diagnostic?.record(VpnEvent.serviceQueryFailed);
      if (current()) {
        setState(() {
          tunnelWatchdog.reset();
          tunnelHealth = TunnelHealth.unavailable;
          handshakeVerified = false;
          serviceStateUnknown = true;
        });
        KlyxTray.instance.updateStatus(connected, verified: false);
      }
    } finally {
      polling = false;
      if (current() &&
          !serviceStateUnknown &&
          !connected &&
          autoReconnect &&
          desiredConnected) {
        unawaited(_attemptReconnect());
      }
    }
  }

  Future<void> _restoreTunnelDetails({int? epoch}) async {
    final details = await vpn.readTunnelDetails();
    if (!mounted || (epoch != null && (busy || operationEpoch != epoch))) {
      return;
    }
    if (details.ip != null) vpnIpAddress = details.ip;
    if (details.started != null) connectedSince = details.started;
  }

  Future<void> _updateTransfer({int? epoch}) async {
    final next = await vpn.readTransfer();
    if (!mounted || (epoch != null && (busy || operationEpoch != epoch))) {
      return;
    }
    if (next == null) {
      transfer = null;
      transferAt = null;
      downloadRate = 0;
      uploadRate = 0;
      return;
    }
    final now = DateTime.now();
    final elapsed = transferAt == null
        ? 0.0
        : now.difference(transferAt!).inMilliseconds / 1000.0;
    if (transfer != null &&
        elapsed > 0 &&
        next.received >= transfer!.received &&
        next.sent >= transfer!.sent) {
      downloadRate = (next.received - transfer!.received) / elapsed;
      uploadRate = (next.sent - transfer!.sent) / elapsed;
    } else {
      downloadRate = 0;
      uploadRate = 0;
    }
    transfer = next;
    transferAt = now;
  }

  static String formatBytes(num bytes) {
    if (bytes < 1024) return '${bytes.toStringAsFixed(0)} B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<void> _loadNodes() async {
    try {
      final results = await api.nodes();
      if (mounted) {
        setState(() {
          nodes = results;
          _applyShieldAccess(_nodeShieldAccess(results));
          subscriptionRequired = false;
          serverLatencies = {};
          latenciesUpdatedAt = null;
          nodeListVersion++;
          if (nodeId == null ||
              !results.any(
                (n) => n['id'] == nodeId && NodeAccess.canChoose(n),
              )) {
            final available = results.where(NodeAccess.canChoose).firstOrNull;
            nodeId = available?['id']?.toString();
          }
        });
        unawaited(_refreshLatencies());
      }
    } on KlyxApiError catch (e) {
      if (e.status == 402) {
        // An active login is NOT a paid subscription. Keep the session and
        // show real tariff plans instead of reporting a failed registration.
        if (mounted) {
          setState(() {
            subscriptionRequired = true;
            _applyShieldAccess(false);
            nodes = [];
            nodeId = null;
            error = null;
            currentPage = 5;
          });
        }
        unawaited(_loadBilling());
        return;
      }
      if (mounted) {
        setState(() {
          error = e.message;
          if (e.status == 401 || e.status == 423 || e.status == 410) {
            loggedIn = false;
            _applyShieldAccess(false);
            nodes = [];
            nodeId = null;
          }
        });
      }
    }
  }

  Future<void> _saveInstallationPending(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('klyx.installation_pending.v1', value);
    installationPending = value;
    if (mounted) setState(() {});
  }

  Future<void> _newAccount() async {
    await _run(() async {
      try {
        // Always re-use the saved installation identity. Inactive profiles
        // are NOT silently replaced with new accounts.
        await api.signInInstallation();
      } on KlyxApiError catch (e) {
        if (e.status != 423) rethrow;
        installationLookupCode = await api.installationLookupCode;
        await _saveInstallationPending(true);
        loggedIn = false;
        _applyShieldAccess(false);
        nodes.clear();
        nodeId = null;
        return;
      }
      installationLookupCode = await api.installationLookupCode;
      await _saveInstallationPending(false);
      loggedIn = true;
      // Server discovery is a separate step. Failure here must not be
      // confused with failure to create or sign into the account.
      await _loadNodes();
    });
  }

  Future<void> _loadBilling() async {
    if (tariffsLoading) return;
    if (mounted) {
      setState(() {
        tariffsLoading = true;
        tariffError = null;
      });
    }
    try {
      // Public catalogue must render even if account/invoice requests fail.
      final plans = await api.plans();
      if (!mounted) return;
      setState(() => tariffPlans = plans);
      if (loggedIn) {
        try {
          final status = await api.billingMe();
          if (!mounted) return;
          setState(() => billingStatus = status);
          if (subscriptionRequired &&
              status['subscription'] is Map &&
              status['subscription']['active'] == true) {
            await _loadNodes();
          }
        } on KlyxApiError catch (e) {
          if (!mounted) return;
          setState(() {
            billingStatus = null;
            tariffError =
                'Тарифи завантажено. Не вдалося перевірити підписку: ${e.message}';
          });
        }
        try {
          final invoices = await api.invoices();
          if (!mounted) return;
          setState(() => userInvoices = invoices);
        } on KlyxApiError catch (e) {
          if (!mounted) return;
          setState(() {
            userInvoices = [];
            tariffError ??=
                'Тарифи завантажено. Не вдалося перевірити рахунки: ${e.message}';
          });
        }
      } else if (mounted) {
        setState(() {
          billingStatus = null;
          userInvoices = [];
        });
      }
    } on KlyxApiError catch (e) {
      if (mounted) setState(() => tariffError = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => tariffError = 'Не вдалося завантажити тарифи із білінгу.',
        );
      }
    } finally {
      if (mounted) setState(() => tariffsLoading = false);
    }
  }

  Future<void> _createInvoice(String planId) async {
    if (busy) return;
    if (!loggedIn) {
      await _registerEmail();
      return;
    }
    final selectedPlan = tariffPlans
        .where((plan) => plan['id'] == planId)
        .firstOrNull;
    if (selectedPlan != null && selectedPlan['price_minor'] == 0) {
      await _run(() async {
        final status = await api.billingMe();
        billingStatus = status;
        if (status['subscription'] is Map &&
            status['subscription']['active'] == true) {
          throw const KlyxApiError(
            'Безкоштовний тариф недоступний при активній підписці.',
          );
        }
        final subscription = await api.activateFreePlan(planId);
        if (subscription['active'] != true) {
          throw const KlyxApiError('Не вдалося активувати безкоштовний тариф.');
        }
        subscriptionRequired = false;
        tariffNotice =
            'Безкоштовний тариф активовано. '
            'Тепер можна вибрати сервер і підключити VPN.';
        // Paid-access status changed. Refresh live VPN locations separately.
        await _loadNodes();
      });
      await _loadBilling();
      return;
    }
    await _run(() async {
      final url = await api.checkout(planId);
      if (!mounted || !loggedIn) return;
      try {
        await Process.start('explorer.exe', [
          url.toString(),
        ], runInShell: false);
      } catch (_) {
        throw const KlyxApiError('Не вдалося відкрити оплату.');
      }
      tariffNotice =
          'Рахунок готовий. Завершіть оплату в браузері та оновіть підписку.';
      currentPage = 5;
    });
    await _loadBilling();
  }

  Future<void> _registerEmail() async {
    if (busy) return;
    final credentials = await showKlyxRegistrationDialog(context);
    if (credentials == null || !mounted) return;
    String? createdId;
    bool welcomeActivated = false;
    await _run(() async {
      createdId = await api.registerEmail(
        email: credentials.email,
        password: credentials.password,
      );
      await _saveInstallationPending(false);
      loggedIn = true;
      subscriptionRequired = true;
      try {
        accountData = await api.me();
      } on KlyxApiError catch (e) {
        // A temporary /me outage must not turn a completed registration
        // into a false failure. Authentication revocations remain fatal.
        if (e.status == 401 || e.status == 410 || e.status == 423) rethrow;
        accountData = null;
      }
      currentPage = 5;
      // The 14-day trial plan has price_minor=0. Activate it via the
      // server's one-time claim ledger: never create a payment invoice and
      // never grant a second free period on a repeated request.
      tariffNotice = 'Акаунт створено. Перевіряємо підписку…';
      try {
        final current = await api.billingMe();
        final subscription = current['subscription'];
        if (subscription is Map && subscription['active'] == true) {
          welcomeActivated = true;
          subscriptionRequired = false;
          tariffNotice = null;
          await _loadNodes();
          return;
        }
        if (subscription is! Map ||
            subscription['status'] != 'none' ||
            subscription['active'] != false)
          return;
        final available = await api.plans();
        final welcome = available
            .where(
              (plan) =>
                  (plan['code'] == 'basic_trial_14' ||
                      plan['code'] == 'plus_trial_14') &&
                  plan['price_minor'] == 0 &&
                  plan['duration_days'] == 14 &&
                  (plan['active'] == true || plan['active'] == 1),
            )
            .firstOrNull;
        if (welcome == null) {
          tariffNotice =
              'Акаунт створено. Безкоштовний стартовий тариф тимчасово '
              'недоступний — перевірте тарифи або зверніться до підтримки.';
        } else {
          final result = await api.activateFreePlan(welcome['id'].toString());
          if (result['active'] == true) {
            welcomeActivated = true;
            subscriptionRequired = false;
            tariffNotice =
                'Безкоштовний тариф активовано. '
                'Платіж і рахунок не потрібні.';
            await _loadNodes();
          } else {
            tariffNotice =
                'Акаунт створено. Безкоштовний період не підтверджений '
                'сервером — перевірте тарифи.';
          }
        }
      } on KlyxApiError catch (e) {
        tariffNotice =
            'Акаунт створено, але стартовий тариф не активовано: '
            '${e.message}';
      } catch (_) {
        tariffNotice =
            'Акаунт створено. Не вдалося перевірити стартовий тариф; '
            'повторіть перевірку в розділі «Тарифи».';
      }
    });
    if (createdId == null || !mounted) return;
    await _loadBilling();
    // VPN provisioning requires an active free or paid server entitlement.
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const AppText('Акаунт створено'),
        content: SelectableText(
          'Ваш логін (ID клієнта): $createdId\n\n'
          'Збережи цей ID. Для входу можна використовувати email або ID '
          'та пароль. '
          '${welcomeActivated ? 'Безкоштовний тариф активовано. '
                    'Оберіть локацію та підключайтеся.' : 'Стартовий тариф поки не активований. Перевірте '
                    'розділ «Тарифи». '}',
          style: const TextStyle(fontSize: 14.4),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: createdId!));
            },
            icon: const Icon(Icons.copy_rounded),
            label: const AppText('Копіювати ID'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog),
            child: AppText(
              welcomeActivated ? 'Продовжити' : 'Перейти до тарифів',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _login() async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final loginForm = GlobalKey<FormState>();
    var recoverPassword = false;
    var reveal = false;
    try {
      final submitted = await showDialog<bool>(
        context: context,
        builder: (dialog) => StatefulBuilder(
          builder: (dialog, update) => AlertDialog(
            backgroundColor: fPanel,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(19.8),
            ),
            titlePadding: const EdgeInsets.fromLTRB(20.7, 21.6, 20.7, 0),
            contentPadding: const EdgeInsets.fromLTRB(20.7, 13.5, 20.7, 0),
            actionsPadding: const EdgeInsets.fromLTRB(16.2, 7.2, 19.8, 18),
            title: Row(
              children: [
                Icon(Icons.shield_rounded, color: fBlue, size: 27),
                const SizedBox(width: 9.7),
                Expanded(
                  child: AppText(
                    'Увійти в KlyxVPN',
                    style: TextStyle(
                      fontSize: 22.5,
                      color: fText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 378,
              child: SingleChildScrollView(
                child: AutofillGroup(
                  child: Form(
                    key: loginForm,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          'Для підключення до захищених VPN-серверів.',
                          style: TextStyle(color: fMuted, fontSize: 13.5),
                        ),
                        const SizedBox(height: 16.2),
                        TextFormField(
                          controller: emailController,
                          autofocus: false,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [
                            AutofillHints.username,
                            AutofillHints.email,
                          ],
                          decoration: InputDecoration(
                            labelText: 'Email або ID клієнта',
                            prefixIcon: const Icon(Icons.alternate_email),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.8),
                            ),
                          ),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? 'Введіть email або ID клієнта'
                              : null,
                        ),
                        const SizedBox(height: 11.3),
                        TextFormField(
                          controller: passwordController,
                          obscureText: !reveal,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) {
                            if (loginForm.currentState?.validate() == true) {
                              Navigator.pop(dialog, true);
                            }
                          },
                          decoration: InputDecoration(
                            labelText: 'Пароль',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.8),
                            ),
                            suffixIcon: IconButton(
                              tooltip: reveal
                                  ? 'Приховати пароль'
                                  : 'Показати пароль',
                              icon: Icon(
                                reveal
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                              onPressed: () => update(() => reveal = !reveal),
                            ),
                          ),
                          validator: (v) =>
                              (v ?? '').isEmpty ? 'Введіть пароль' : null,
                        ),
                        const SizedBox(height: 5.7),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              recoverPassword = true;
                              Navigator.pop(dialog, false);
                            },
                            child: AppText(
                              'Забули пароль?',
                              style: TextStyle(
                                color: fBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const AppText('Скасувати'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: fBlue,
                  padding: const EdgeInsets.symmetric(
                    vertical: 11.7,
                    horizontal: 19.8,
                  ),
                ),
                onPressed: () {
                  if (loginForm.currentState?.validate() == true) {
                    Navigator.pop(dialog, true);
                  }
                },
                icon: const Icon(Icons.login_rounded, size: 17.1),
                label: const AppText('Увійти'),
              ),
            ],
          ),
        ),
      );
      if (recoverPassword && mounted) {
        final recovered = await showKlyxPasswordRecoveryDialog(
          context,
          api: api,
          initialEmail: emailController.text.contains('@')
              ? emailController.text.trim()
              : '',
        );
        if (mounted && recovered == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Пароль змінено. Увійдіть з новим паролем.'),
            ),
          );
        }
        return;
      }
      if (submitted != true) return;
      await _run(() async {
        await api.signIn(
          email: emailController.text,
          password: passwordController.text,
        );
        await _saveInstallationPending(false);
        loggedIn = true;
        await _loadNodes();
      });
    } finally {
      emailController.dispose();
      passwordController.dispose();
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (busy || !mounted) return;
    operationEpoch++;
    _shieldLastCheck = null;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
      diagnostic?.record(VpnEvent.operationSucceeded);
    } on KlyxApiError catch (e) {
      diagnostic?.record(VpnEvent.operationFailed);
      if (e.status == 401 ||
          e.status == 423 ||
          e.status == 402 ||
          e.status == 410) {
        await _persistDesired(false);
      }
      if (e.status == 401 || e.status == 423) {
        accountData = null;
        loggedIn = false;
        _applyShieldAccess(false);
        nodes.clear();
        nodeId = null;
      }
      if (e.status == 410) {
        await _saveInstallationPending(false);
        try {
          await vpn.closeErasedAccount(
            accountId: accountData?['id']?.toString(),
          );
        } catch (_) {
          // Server-side revocation stays authoritative.
        }
        loggedIn = false;
        _applyShieldAccess(false);
        accountData = null;
        connected = false;
        handshakeVerified = false;
        sessionDns = null;
        nodes.clear();
      }
      setState(() => error = e.message);
    } catch (e) {
      diagnostic?.record(VpnEvent.operationFailed);
      setState(() {
        error = e is StateError
            ? e.message.toString()
            : 'Не вдалося виконати операцію. Перевір WireGuard та мережу.';
      });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Reconnection is opt-in. Never restart a tunnel after an intentional stop.
  Future<void> _setAutoReconnect(bool value) async {
    if (busy) return;
    autoReconnect = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('klyx.auto_reconnect.v1', value);
    if (!value) {
      await _persistDesired(false);
    } else if (connected && nodeId != null && !serviceStateUnknown) {
      await _persistDesired(true);
    }
    reconnectPolicy.reset();
    if (mounted) setState(() {});
  }

  Future<void> _persistDesired(bool value) async {
    desiredConnected = value;
    reconnectNodeId = value ? nodeId : null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('klyx.desired_connected.v1', value);
    if (value && reconnectNodeId != null) {
      await prefs.setString('klyx.reconnect_node.v1', reconnectNodeId!);
    } else {
      await prefs.remove('klyx.reconnect_node.v1');
      reconnectPolicy.reset();
    }
  }

  Future<void> _attemptReconnect() async {
    if (!mounted ||
        busy ||
        connected ||
        serviceStateUnknown ||
        !autoReconnect ||
        !desiredConnected ||
        !loggedIn ||
        nodeId == null ||
        nodeId != reconnectNodeId ||
        !wireguardInstalled ||
        !administrator) {
      return;
    }
    if (!reconnectPolicy.reserve(DateTime.now())) {
      if (reconnectPolicy.attempts >= ReconnectPolicy.maxAttempts) {
        diagnostic?.record(VpnEvent.reconnectBudgetExhausted);
      }
      return;
    }
    await _toggle(automatic: true);
  }

  Future<void> _toggle({bool automatic = false}) async {
    if (busy || !mounted) return;
    final requestedDisconnect = !automatic && connected;
    diagnostic?.record(
      automatic
          ? VpnEvent.reconnectRequested
          : requestedDisconnect
          ? VpnEvent.disconnectRequested
          : VpnEvent.connectRequested,
    );
    tunnelWatchdog.reset();
    if (!automatic) reconnectPolicy.reset();
    await _run(() async {
      if (requestedDisconnect) await _persistDesired(false);
      handshakeVerified = false;
      serviceStateUnknown = true;
      final running = await vpn.isConnected();
      serviceStateUnknown = false;
      connected = running;
      if (running && !requestedDisconnect) {
        handshakeVerified = await vpn.hasRecentHandshake();
        return;
      }
      if (requestedDisconnect) {
        if (running) await vpn.disconnect();
        connected = false;
        handshakeVerified = false;
        sessionDns = null;
        connectedSince = null;
        vpnIpAddress = null;
        transfer = null;
        transferAt = null;
        downloadRate = 0;
        uploadRate = 0;
        return;
      }
      final node = nodes.where((n) => n['id'] == nodeId).firstOrNull;
      if (node == null) throw StateError('Вибери VPN-сервер.');
      if (!automatic) await _persistDesired(autoReconnect);
      // A VPN connection needs official WireGuard installed and admin rights.
      await vpn.checkInstalled();
      await vpn.checkAdministrator();
      final profile = await api.me();
      final accountId = profile['id'];
      if (accountId is! String || accountId.isEmpty) {
        throw StateError('Не вдалося перевірити акаунт.');
      }
      accountData = profile;
      var devices = await api.devices();
      final pair = await vpn.keys(
        accountId: accountId,
        registeredKeys: devices.map((d) => d['public_key']).whereType<String>(),
      );
      if (!devices.any((d) => d['public_key'] == pair.publicKey)) {
        try {
          await api.addDevice(pair.publicKey);
        } on KlyxApiError catch (e) {
          if (e.status != 409) rethrow;
          // A concurrent registration may already have succeeded for us.
          final refreshed = await api.devices();
          if (!refreshed.any((d) => d['public_key'] == pair.publicKey)) rethrow;
        }
        devices = await api.devices();
      }
      var device = devices
          .where((d) => d['public_key'] == pair.publicKey)
          .firstOrNull;
      if (device == null) {
        throw StateError('VPN API не зареєстрував цей комп’ютер.');
      }
      final nodeName = node['id']?.toString() ?? '';
      if (!multiHop && RegExp(r'^node-[0-9a-f]{16}$').hasMatch(nodeName)) {
        await api.enroll(device['id'].toString(), nodeName);
        // Enrollment can allocate the VPN IP. Fetch the latest device state.
        devices = await api.devices();
        device = devices
            .where((d) => d['public_key'] == pair.publicKey)
            .firstOrNull;
        if (device == null) {
          throw StateError('Пристрій зник після прив’язки до VPN-сервера.');
        }
      }
      final multiHopProfile = multiHop
          ? MultiHopProfile.fromJson(
              await api.enrollMultiHop(device['id'].toString()),
            )
          : null;
      final ip =
          multiHopProfile?.addressV4.split('/').first ??
          device['vpn_ip']?.toString() ??
          '';
      if (ip.isEmpty) {
        throw StateError('Сервер не видав VPN IP для цього пристрою.');
      }
      // Refresh entitlement and resolver metadata before every connection.
      // The normal VPN resolver remains available if the check fails.
      Map<String, dynamic> freshShield = {};
      try {
        if (multiHopProfile == null) {
          final fresh = await api.nodes();
          _applyShieldAccess(_nodeShieldAccess(fresh));
          freshShield =
              fresh.where((n) => n['id'] == node['id']).firstOrNull ?? {};
        }
      } on KlyxApiError catch (e) {
        _applyShieldAccess(_shieldDenied(e) ? false : null);
      } catch (_) {
        _applyShieldAccess(null);
      }
      if (!shieldAllowed || shieldAccessPending) freshShield = {};
      final selectedDns =
          multiHopProfile?.dns ??
          KlyxShieldDns.select(
            defaultDns: (node['dns'] ?? '1.1.1.1').toString(),
            requested: await _shieldRequestedSafely(),
            node: freshShield,
          );
      sessionDns = null;
      if (multiHopProfile != null) {
        await vpn.connectMultiHop(pair.privateKey, multiHopProfile);
      } else {
        await vpn.connect(
          privateKey: pair.privateKey,
          address: '$ip/32',
          publicKey: node['public_key'].toString(),
          endpoint: '${node['endpoint']}:${node['port']}',
          dns: selectedDns,
        );
      }
      connected = await vpn.isConnected();
      sessionDns = connected ? selectedDns : null;
      if (connected) await _persistDesired(autoReconnect);
      handshakeVerified = connected && await vpn.hasRecentHandshake();
      _observeTunnel(connected, handshakeVerified);
      if (handshakeVerified) reconnectPolicy.reset();
      if (connected) {
        vpnIpAddress = ip;
        connectedSince = DateTime.now();
        await _updateTransfer();
      }
    });
    KlyxTray.instance.updateStatus(connected, verified: handshakeVerified);
  }

  /// Refresh live ICMP measurements without blocking the interface.
  /// Unknown ICMP latency is NOT proof that a server is offline.
  Future<void> _refreshLatencies() async {
    if (latencyPolling ||
        !mounted ||
        nodes.isEmpty ||
        (currentPage != 0 && currentPage != 1)) {
      return;
    }
    latencyPolling = true;
    final version = nodeListVersion;
    final currentNodes = nodes.where(NodeAccess.canChoose).toList();
    try {
      final readings = await NodeLatency.measure(currentNodes);
      if (!mounted || version != nodeListVersion) return;
      setState(() {
        serverLatencies = readings;
        latenciesUpdatedAt = DateTime.now();
      });
    } catch (_) {
      // No fake ping values; keep the previous real readings.
    } finally {
      latencyPolling = false;
    }
  }

  String latencyText(Map<String, dynamic> node) {
    final ms = serverLatencies[node['id']?.toString()];
    if (ms != null) return '$ms ms';
    return latenciesUpdatedAt == null ? 'Пінг…' : '— ms';
  }

  ConnectionQuality quality(Map<String, dynamic> node) =>
      ConnectionQuality.fromLatency(
        serverLatencies[node['id']?.toString()],
        stale:
            latenciesUpdatedAt == null ||
            DateTime.now().difference(latenciesUpdatedAt!) >
                const Duration(seconds: 90),
      );

  Widget qualityIndicator(Map<String, dynamic> node) {
    final q = quality(node);
    final tint = switch (q) {
      ConnectionQuality.excellent || ConnectionQuality.good => palette.success,
      ConnectionQuality.fair => palette.warning,
      ConnectionQuality.poor => palette.danger,
      ConnectionQuality.unknown => fMuted,
    };
    return Tooltip(
      message: LanguageSettings.translate(
        Localizations.localeOf(context),
        'Оцінка за затримкою до сервера',
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.signal_cellular_alt_rounded, color: tint, size: 17.1),
          const SizedBox(width: 5),
          AppText(
            q.label,
            style: TextStyle(
              color: tint,
              fontSize: 11.7,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget nodeFlag(Map<String, dynamic> node, {double width = 28}) =>
      CountryFlag(
        countryCode: (node['country_code'] ?? '').toString(),
        width: width,
        height: width * 0.67,
      );

  Future<void> _selectFastest() async {
    if (busy || connected || !loggedIn || nodes.isEmpty) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final measured = await NodeLatency.measure(
        nodes.where(NodeAccess.canChoose).toList(),
      );
      if (!mounted) return;
      final fastest = NodeLatency.chooseBestId(measured);
      setState(() {
        serverLatencies = measured;
        if (fastest != null) {
          nodeId = fastest;
        } else {
          error = 'Не вдалося виміряти затримку серверів. Обери сервер вручну.';
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Не вдалося перевірити затримку серверів.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _openLocationPicker() async {
    if (!mounted || busy || nodes.isEmpty) return;
    String search = '';
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) {
          final items = nodes.where((node) {
            final text =
                ('${node['country_code'] ?? ''} '
                        '${node['country'] ?? ''} ${node['city'] ?? ''} '
                        '${displayCountry(node)}')
                    .toLowerCase();
            return text.contains(search.toLowerCase().trim());
          }).toList();
          items.sort((a, b) {
            final aMs = serverLatencies[a['id']?.toString()];
            final bMs = serverLatencies[b['id']?.toString()];
            if (aMs == null && bMs == null) return 0;
            if (aMs == null) return 1;
            if (bMs == null) return -1;
            return aMs.compareTo(bMs);
          });
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(19.8),
            ),
            backgroundColor: fBg,
            child: SizedBox(
              width: (MediaQuery.sizeOf(dialogContext).width - 70).clamp(
                250.0,
                477.0,
              ),
              height: (MediaQuery.sizeOf(dialogContext).height - 96).clamp(
                245.0,
                441.0,
              ),
              child: Padding(
                padding: const EdgeInsets.all(19.8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.public_rounded, color: fCyan),
                        const SizedBox(width: 8.1),
                        Expanded(
                          child: Text(
                            'Оберіть VPN-локацію',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: fText,
                              fontSize: 20.7,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Закрити',
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: Icon(Icons.close, color: fMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.1),
                    if (connected)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.1),
                        child: AppText(
                          'Щоб змінити сервер, спочатку відключіть VPN.',
                          style: TextStyle(color: fMuted, fontSize: 12.6),
                        ),
                      ),
                    TextField(
                      autofocus: false,
                      onChanged: (value) => update(() => search = value),
                      decoration: InputDecoration(
                        hintText: 'Пошук за країною або містом',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: fPanel,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.8),
                        ),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 9.7),
                    Expanded(
                      child: items.isEmpty
                          ? const Center(child: AppText('Локацій не знайдено'))
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 6.5),
                              itemBuilder: (context, index) {
                                final node = items[index];
                                final selectedNode = node['id'] == nodeId;
                                return Material(
                                  color: selectedNode
                                      ? palette.selected
                                      : fPanel,
                                  borderRadius: BorderRadius.circular(11.7),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(11.7),
                                    onTap:
                                        connected || !NodeAccess.canChoose(node)
                                        ? null
                                        : () => Navigator.pop(
                                            dialogContext,
                                            node['id']?.toString(),
                                          ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 13.5,
                                        vertical: 10.8,
                                      ),
                                      child: Row(
                                        children: [
                                          nodeFlag(node, width: 30.6),
                                          const SizedBox(width: 11.3),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  displayCountry(node),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: fText,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Text(
                                                  NodeAccess.canChoose(node)
                                                      ? 'UDP ${node['port'] ?? '—'}'
                                                      : NodeAccess.message(
                                                          node,
                                                          Localizations.localeOf(
                                                            context,
                                                          ),
                                                        ),
                                                  style: TextStyle(
                                                    color: fMuted,
                                                    fontSize: 12.6,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            latencyText(node),
                                            style: TextStyle(
                                              color: fBlue,
                                              fontSize: 12.6,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 9.7),
                                          Icon(
                                            !NodeAccess.canChoose(node)
                                                ? Icons.lock_outline_rounded
                                                : selectedNode
                                                ? Icons.check_circle
                                                : Icons.chevron_right,
                                            color: fBlue,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 8.1),
                    Text(
                      'Пінг оновлюється автоматично кожні 6 секунд. '
                      '«—» означає, що сервер не відповідає на ICMP.',
                      style: TextStyle(color: fMuted, fontSize: 12.6),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (selected != null &&
        mounted &&
        !connected &&
        !busy &&
        nodes.any(
          (node) =>
              node['id']?.toString() == selected && NodeAccess.canChoose(node),
        )) {
      setState(() => nodeId = selected);
    }
  }

  String displayCountry(Map<String, dynamic> node) {
    const names = {'PL': 'Польща', 'NL': 'Нідерланди', 'US': 'США'};
    final code = node['country_code']?.toString() ?? '';
    final country = LanguageSettings.translate(
      Localizations.localeOf(context),
      names[code] ?? node['country']?.toString() ?? code,
    );
    final city = node['city']?.toString() ?? '';
    return city.isEmpty ? country : '$country · $city';
  }

  KlyxPalette get palette => KlyxPalette.of(context);
  Color get fBg => palette.background;
  Color get fNav =>
      palette.dark ? const Color(0xff243354) : const Color(0xffe6e9ff);
  Color get fPanel => pastelSurface;
  Color get fRow =>
      palette.dark ? const Color(0xff243656) : const Color(0xffedf1ff);
  Color get fBorder =>
      palette.dark ? const Color(0xff34486c) : const Color(0xffdce4f7);
  Color get fCyan => const Color(0xff5266ef);
  Color get fBlue => const Color(0xff4961ea);
  Color get fText => pastelInk;
  Color get fMuted => pastelMuted;

  BoxDecoration fBox() => BoxDecoration(
    color: fPanel,
    borderRadius: BorderRadius.circular(19.8),
    border: Border.all(color: fBorder),
  );

  Widget fBadge(String message, Color tint) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14.4, vertical: 8.1),
    decoration: BoxDecoration(
      color: tint.withValues(alpha: .085),
      borderRadius: BorderRadius.circular(36),
      border: Border.all(color: tint.withValues(alpha: .24)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 9.9, color: tint),
        const SizedBox(width: 7.3),
        AppText(
          message,
          style: TextStyle(
            color: tint,
            fontSize: 12.6,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  void _navigate(int index) {
    if (currentPage == index) return;
    setState(() {
      currentPage = index;
      error = null;
    });
    if (index == 0 || index == 1) unawaited(_refreshLatencies());
    if (index == 2 && loggedIn) unawaited(_refreshAccount());
    if (index == 5) unawaited(_loadBilling());
  }

  Future<void> _refreshAccount() async {
    if (!loggedIn || busy) return;
    await _run(() async {
      accountData = await api.me();
    });
    if (loggedIn) await _loadBilling();
  }

  Widget fMenu(IconData icon, String title, int index) {
    final selected = currentPage == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.4),
      child: Material(
        color: selected ? const Color(0xff1767d4) : Colors.transparent,
        borderRadius: BorderRadius.circular(12.6),
        child: InkWell(
          borderRadius: BorderRadius.circular(12.6),
          onTap: () => _navigate(index),
          child: Padding(
            // Keep full navigation labels on one line in all supported
            // languages. The active background already indicates selection:
            // a trailing chevron stole width from long translations.
            padding: const EdgeInsets.symmetric(
              horizontal: 10.8,
              vertical: 10.8,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18.9,
                  color: selected ? Colors.white : const Color(0xffc8dcef),
                ),
                const SizedBox(width: 8.1),
                Expanded(
                  child: Tooltip(
                    message: LanguageSettings.translate(
                      Localizations.localeOf(context),
                      title,
                    ),
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: AppText(
                        title,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.4,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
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

  // A functional Windows layout adapted from the KlyxVPN Android design.
  // Never substitute design-only data for VPN status, ping, speed or IP.
  Color get pastelInk =>
      palette.dark ? const Color(0xffe6eeff) : const Color(0xff101f42);
  Color get pastelMuted =>
      palette.dark ? const Color(0xffa4b7d6) : const Color(0xff647391);
  Color get pastelSurface =>
      palette.dark ? const Color(0xff172440) : const Color(0xeaffffff);
  Color get pastelOutline =>
      palette.dark ? const Color(0xff34486c) : const Color(0x67ffffff);

  BoxDecoration pastelCard({double radius = 23}) => BoxDecoration(
    color: pastelSurface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: pastelOutline, width: 1.5),
    boxShadow: [
      BoxShadow(
        color: const Color(0xff395fa3)
            .withValues(alpha: palette.dark ? .09 : .06),
        blurRadius: 22.5,
        offset: const Offset(0, 9),
      ),
    ],
  );

  Widget pastelMenuItem(IconData icon, String label, int page) {
    final active = currentPage == page;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: active
            ? (palette.dark ? const Color(0xff24385b) : const Color(0xffe1e8fc))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(11.7),
        child: InkWell(
          key: ValueKey<String>('pastel-menu-$page'),
          borderRadius: BorderRadius.circular(11.7),
          hoverColor: const Color(0xff6788ec).withValues(alpha: .09),
          onTap: () => _navigate(page),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 17.1,
                  color: active ? const Color(0xff4167f0) : pastelMuted,
                ),
                const SizedBox(width: 10.5),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: pastelInk,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 11.7,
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

  Widget pastelSidebar() => Container(
    width: 204,
    decoration: BoxDecoration(
      color: palette.dark ? const Color(0xff111c35) : const Color(0xb8ffffff),
      border: Border(right: BorderSide(color: pastelOutline, width: 1.3)),
    ),
    padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 33.3,
              width: 33.3,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff625dff), Color(0xff0aabed)],
                ),
                borderRadius: BorderRadius.circular(11.7),
              ),
              child: const Text(
                'KV',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.4,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 9.7),
            Text(
              'KlyxVPN',
              style: TextStyle(
                color: pastelInk,
                fontSize: 18.9,
                letterSpacing: -.8,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                pastelMenuItem(
                  Icons.home_rounded,
                  pastelTranslate(context, 'Головна'),
                  0,
                ),
                pastelMenuItem(
                  Icons.public_rounded,
                  pastelTranslate(context, 'Локації'),
                  1,
                ),
                pastelMenuItem(
                  Icons.bar_chart_rounded,
                  pastelTranslate(context, 'Статистика'),
                  6,
                ),
                pastelMenuItem(
                  Icons.person_outline_rounded,
                  pastelTranslate(context, 'Акаунт'),
                  2,
                ),
                pastelMenuItem(
                  Icons.credit_card_rounded,
                  pastelTranslate(context, 'Тарифи'),
                  5,
                ),
                pastelMenuItem(
                  Icons.settings_outlined,
                  pastelTranslate(context, 'Налаштування'),
                  3,
                ),
                pastelMenuItem(
                  Icons.help_outline_rounded,
                  pastelTranslate(context, 'Допомога'),
                  4,
                ),
              ],
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: pastelOutline)),
          ),
          child: Row(
            children: [
              Icon(
                handshakeVerified
                    ? Icons.verified_user_rounded
                    : Icons.shield_outlined,
                color: handshakeVerified
                    ? const Color(0xff15ae6f)
                    : const Color(0xff5d78bb),
                size: 16.2,
              ),
              const SizedBox(width: 8.1),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pastelTranslate(context, 'KlyxVPN для Windows'),
                      style: TextStyle(
                        color: pastelInk,
                        fontWeight: FontWeight.w700,
                        fontSize: 9.9,
                      ),
                    ),
                    Text(
                      'Beta 0.5.30 · WireGuard',
                      style: TextStyle(color: pastelMuted, fontSize: 9.9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // On narrow Windows viewports a true icon rail replaces the wide sidebar.
  // Navigation remains available; nothing is scaled or clipped.
  Widget pastelCompactRail({required bool expanded}) {
    const entries = <(IconData, int)>[
      (Icons.home_rounded, 0),
      (Icons.public_rounded, 1),
      (Icons.bar_chart_rounded, 6),
      (Icons.person_outline_rounded, 2),
      (Icons.credit_card_rounded, 5),
      (Icons.settings_outlined, 3),
      (Icons.help_outline_rounded, 4),
    ];

    final locale = Localizations.localeOf(context);
    return AnimatedContainer(
      key: const ValueKey<String>('pastel-compact-rail'),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: expanded ? 148 : 61.2,
      decoration: BoxDecoration(
        color: palette.dark ? const Color(0xff111c35) : const Color(0xddffffff),
        border: Border(right: BorderSide(color: pastelOutline)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 11.3),
          Container(
            width: 33.3,
            height: 33.3,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff625dff), Color(0xff0aabed)],
              ),
              borderRadius: BorderRadius.circular(10.8),
            ),
            child: const Text(
              'KV',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12.6,
              ),
            ),
          ),
          Semantics(
            label: expanded ? 'Collapse navigation' : 'Expand navigation',
            button: true,
            child: IconButton(
              key: const ValueKey<String>('pastel-compact-dropdown'),
              tooltip: '', // avoid duplicate menu tooltip labels
              icon: Icon(
                expanded ? Icons.menu_open_rounded : Icons.menu_rounded,
                size: 21,
                color: pastelInk,
              ),
              onPressed: () => setState(() => _compactMenuExpanded = !expanded),
            ),
          ),
          const SizedBox(height: 3),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 6.3),
              children: [
                for (final (icon, page) in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5.4),
                    child: Tooltip(
                      message: compactNavigationLabel(locale, page),
                      child: Material(
                        borderRadius: BorderRadius.circular(11.7),
                        color: currentPage == page
                            ? (palette.dark
                                  ? const Color(0xff24385b)
                                  : const Color(0xffe1e8fc))
                            : Colors.transparent,
                        child: InkWell(
                          key: ValueKey<String>('pastel-menu-$page'),
                          borderRadius: BorderRadius.circular(11.7),
                          hoverColor: const Color(0xff6788ec)
                              .withValues(alpha: .09),
                          onTap: () => _navigate(page),
                          child: SizedBox(
                            height: 37.8,
                            child: Row(
                              mainAxisAlignment: expanded
                                  ? MainAxisAlignment.start
                                  : MainAxisAlignment.center,
                              children: [
                                if (expanded) const SizedBox(width: 10),
                                Icon(
                                  icon,
                                  size: 18.9,
                                  color: currentPage == page
                                      ? const Color(0xff435bfa)
                                      : pastelInk,
                                ),
                                if (expanded) ...[
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      compactNavigationLabel(locale, page),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: pastelInk,
                                        fontSize: 12.6,
                                        fontWeight: currentPage == page
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10.8),
            child: Icon(
              handshakeVerified
                  ? Icons.verified_user_rounded
                  : Icons.shield_outlined,
              color: handshakeVerified ? const Color(0xff15ae6f) : pastelMuted,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget pastelSpeed(IconData icon, String label, String value) => Expanded(
    child: Row(
      children: [
        Container(
          width: 35.1,
          height: 35.1,
          decoration: BoxDecoration(
            color: palette.dark
                ? const Color(0xff293a69)
                : const Color(0xffe4e9ff),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xff435cfa), size: 19.8),
        ),
        const SizedBox(width: 8.9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: pastelMuted,
                  fontSize: 9.9,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: pastelInk,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget pastelHome() {
    final selectedNode = nodeId == null
        ? null
        : nodes.where((n) => n['id'] == nodeId).firstOrNull;
    final verified = connected && handshakeVerified;
    final stateText = serviceStateUnknown
        ? pastelTranslate(context, 'Стан підключення невідомий')
        : verified
        ? pastelTranslate(context, 'Підключено')
        : connected
        ? pastelTranslate(context, 'Перевірка з’єднання')
        : pastelTranslate(context, 'Не підключено');
    final stateColor = verified
        ? const Color(0xff0a9d57)
        : connected
        ? const Color(0xffa97918)
        : pastelMuted;
    final powerGradient = busy
        ? const [Color(0xff9aa9c3), Color(0xff64789c)]
        : verified
        ? const [Color(0xff55dfab), Color(0xff079b64)]
        : connected
        ? const [Color(0xffffd18d), Color(0xffdc9634)]
        : const [Color(0xff7994ff), Color(0xff3d52ee)];
    final powerGlow = verified
        ? const Color(0xff43c893)
        : connected
        ? const Color(0xffffc16a)
        : const Color(0xff4cc6f7);
    final canToggle = connected || (loggedIn && selectedNode != null);
    final location = selectedNode == null
        ? pastelTranslate(context, 'Оберіть VPN-локацію')
        : displayCountry(selectedNode);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 657),
        child: Column(
          children: [
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              key: const ValueKey<String>('pastel-connection-status'),
              padding: const EdgeInsets.symmetric(
                horizontal: 15.3,
                vertical: 6.3,
              ),
              decoration: BoxDecoration(
                color: stateColor.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(27),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 9, color: stateColor),
                  const SizedBox(width: 8.1),
                  Text(
                    stateText,
                    style: TextStyle(
                      color: stateColor,
                      fontSize: 11.7,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 7.3),
            Semantics(
              label: connected
                  ? pastelTranslate(context, 'Відключити VPN')
                  : pastelTranslate(context, 'Підключити VPN'),
              button: true,
              enabled: !busy,
              child: InkWell(
                key: const ValueKey<String>('pastel-connect'),
                customBorder: const CircleBorder(),
                hoverColor: Colors.white.withValues(alpha: .13),
                onTap: busy
                    ? null
                    : canToggle
                    ? _toggle
                    : () => _navigate(loggedIn ? 1 : 2),
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  width: 133.2,
                  height: 133.2,
                  padding: const EdgeInsets.all(8.1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: powerGlow.withValues(alpha: .16),
                    boxShadow: [
                      BoxShadow(
                        color: powerGlow.withValues(alpha: .24),
                        blurRadius: 22.5,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: powerGradient,
                      ),
                      border: Border.all(color: Colors.white, width: 5),
                    ),
                    child: Center(
                      child: busy
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Icon(
                              Icons.power_settings_new_rounded,
                              size: 52.2,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 7.3),
            Text(
              verified
                  ? pastelTranslate(context, 'VPN-з’єднання захищене')
                  : connected
                  ? pastelTranslate(context, 'Очікуємо підтвердження WireGuard')
                  : pastelTranslate(
                      context,
                      'Захистіть інтернет одним натисканням',
                    ),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: pastelInk,
                fontSize: 14.4,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            ValueListenableBuilder<int>(
              valueListenable: elapsedTick,
              builder: (_, _, _) => Text(
                verified ? fElapsed() : '00:00:00',
                style: TextStyle(
                  color: pastelMuted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8.1),
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey<String>('pastel-server-picker'),
                borderRadius: BorderRadius.circular(19.8),
                onTap: busy || connected ? null : _openLocationPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15.3,
                    vertical: 9,
                  ),
                  decoration: pastelCard(),
                  child: Row(
                    children: [
                      if (selectedNode != null)
                        nodeFlag(selectedNode, width: 27)
                      else
                        const Icon(
                          Icons.public_rounded,
                          size: 27,
                          color: Color(0xff5078ed),
                        ),
                      const SizedBox(width: 10.5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: pastelInk,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.7,
                              ),
                            ),
                            Text(
                              verified
                                  ? pastelTranslate(context, 'VPN активний')
                                  : pastelTranslate(
                                      context,
                                      'Натисніть, щоб вибрати сервер',
                                    ),
                              style: TextStyle(
                                color: pastelMuted,
                                fontSize: 9.9,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selectedNode != null)
                        Text(
                          latencyText(selectedNode),
                          style: const TextStyle(
                            color: Color(0xff109e62),
                            fontSize: 11.7,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      const SizedBox(width: 9.7),
                      Icon(Icons.chevron_right_rounded, color: pastelMuted),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 7.3),
            Row(
              children: [
                Expanded(
                  child: Container(
                    key: const ValueKey('pastel-download-card'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    decoration: pastelCard(radius: 17),
                    child: Row(
                      children: [
                        pastelSpeed(
                          Icons.arrow_downward_rounded,
                          pastelTranslate(context, 'Завантаження'),
                          verified ? '${formatBytes(downloadRate)}/с' : '—',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10.5),
                Expanded(
                  child: Container(
                    key: const ValueKey('pastel-upload-card'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    decoration: pastelCard(radius: 17),
                    child: Row(
                      children: [
                        pastelSpeed(
                          Icons.arrow_upward_rounded,
                          pastelTranslate(context, 'Відвантаження'),
                          verified ? '${formatBytes(uploadRate)}/с' : '—',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7.3),
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: pastelCard(radius: 14.4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11.7,
                      vertical: 8.1,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          color: Color(0xff4860ef),
                          size: 15.3,
                        ),
                        const SizedBox(width: 6.5),
                        Flexible(
                          child: Text(
                            'IP: ${verified ? (vpnIpAddress ?? "—") : "—"}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: pastelInk,
                              fontWeight: FontWeight.w700,
                              fontSize: 9.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10.5),
                Expanded(
                  child: Container(
                    decoration: pastelCard(radius: 14.4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11.7,
                      vertical: 8.1,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.hub_outlined,
                          color: Color(0xff4860ef),
                          size: 15.3,
                        ),
                        const SizedBox(width: 6.5),
                        Flexible(
                          child: Text(
                            pastelTranslate(context, 'Протокол: WireGuard'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: pastelInk,
                              fontWeight: FontWeight.w700,
                              fontSize: 9.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (loggedIn && shieldAllowed)
              KlyxShieldCard(
                compact: true,
                verificationPending: shieldAccessPending,
                sessionUsesShieldDns: KlyxShieldDns.sessionConfigured(
                  tunnelRunning: connected,
                  handshakeVerified: handshakeVerified,
                  sessionDns: sessionDns,
                ),
              ),
            if (error != null) ...[const SizedBox(height: 8.1), fAlert()],
          ],
        ),
      ),
    );
  }

  Widget pastelStatistics() => compactInnerPage(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          pastelTranslate(context, 'Статистика підключення'),
          style: TextStyle(
            color: pastelInk,
            fontSize: 20.7,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5.7),
        Text(
          pastelTranslate(context, 'Реальні дані VPN-з’єднання'),
          style: TextStyle(color: pastelMuted, fontSize: 12.6),
        ),
        const SizedBox(height: 12.2),
        fTraffic(),
      ],
    ),
  );

  Widget fSidebar() => Container(
    width: 208.8,
    margin: const EdgeInsets.fromLTRB(14.4, 14.4, 0, 14.4),
    padding: const EdgeInsets.fromLTRB(15.3, 18, 15.3, 15.3),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [fNav, const Color(0xff0b327b), const Color(0xff1263c1)],
      ),
      borderRadius: BorderRadius.circular(19.8),
    ),
    child: Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(22)),
              child: CustomPaint(painter: KlyxSidebarWaves()),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Keep the version anchored at the bottom while allowing
            // the menu to scroll for longer translations and larger text.
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 45.9,
                          height: 45.9,
                          decoration: BoxDecoration(
                            color: const Color(0xff008bfa),
                            borderRadius: BorderRadius.circular(12.6),
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            color: Colors.white,
                            size: 27.9,
                          ),
                        ),
                        const SizedBox(width: 8.1),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KlyxVPN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21.6,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Windows Desktop',
                                style: TextStyle(
                                  color: Color(0xffa8c4dd),
                                  fontSize: 12.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26.7),
                    fMenu(Icons.power_settings_new_rounded, 'Підключення', 0),
                    fMenu(Icons.public_rounded, 'VPN-локації', 1),
                    fMenu(Icons.person_outline_rounded, 'Мій акаунт', 2),
                    fMenu(Icons.credit_card_outlined, 'Тарифи', 5),
                    fMenu(Icons.tune_rounded, 'Налаштування', 3),
                    fMenu(Icons.info_outline_rounded, 'Про версію', 4),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6.5),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 10.8,
                vertical: 9.9,
              ),
              decoration: BoxDecoration(
                color: const Color(0xff134a9f),
                borderRadius: BorderRadius.circular(12.6),
                border: Border.all(color: const Color(0x5062b4fa)),
              ),
              child: Row(
                children: [
                  Icon(
                    handshakeVerified
                        ? Icons.verified_user_outlined
                        : connected
                        ? Icons.sync_rounded
                        : Icons.shield_outlined,
                    size: 20.7,
                    color: handshakeVerified
                        ? const Color(0xff70e5bb)
                        : const Color(0xffbdd5e9),
                  ),
                  const SizedBox(width: 7.3),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KlyxVPN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.6,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '0.5.30',
                          style: TextStyle(
                            color: Color(0xffa6c3dc),
                            fontSize: 12.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget fState(IconData icon, String label, String value, Color color) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10.8, vertical: 8.1),
        margin: const EdgeInsets.only(bottom: 5.4),
        decoration: BoxDecoration(
          color: fRow,
          borderRadius: BorderRadius.circular(10.8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18.9, color: fCyan),
            const SizedBox(width: 8.9),
            Expanded(
              child: AppText(
                label,
                style: TextStyle(color: fText, fontSize: 13.5),
              ),
            ),
            const SizedBox(width: 5.7),
            Flexible(
              child: AppText(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12.6,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      );

  Widget fSystem() => Container(
    padding: const EdgeInsets.all(14.4),
    decoration: fBox(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.monitor_heart_outlined, color: fCyan, size: 23.4),
            const SizedBox(width: 8.9),
            Expanded(
              child: AppText(
                'Стан системи',
                style: TextStyle(
                  color: fText,
                  fontSize: 17.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9.7),
        fState(
          Icons.security_rounded,
          'WireGuard для Windows',
          wireguardInstalled ? 'Встановлено' : 'Відсутній',
          wireguardInstalled ? palette.success : palette.danger,
        ),
        fState(
          Icons.settings_ethernet_rounded,
          'VPN-служба',
          connected ? 'Працює' : 'Вимкнена',
          connected ? palette.success : fMuted,
        ),
        fState(
          Icons.sync_alt_rounded,
          'VPN-handshake',
          handshakeVerified
              ? 'Підтверджено'
              : connected
              ? 'Очікування'
              : 'Не підтверджено',
          handshakeVerified ? palette.success : fMuted,
        ),
        const SizedBox(height: 0),
        Row(
          children: [
            Expanded(
              child: AppText(
                administrator
                    ? 'Доступ адміністратора: так'
                    : 'Потрібні права адміністратора',
                style: TextStyle(color: fMuted, fontSize: 12.6),
              ),
            ),
            IconButton(
              tooltip: 'Перевірити систему',
              onPressed: busy ? null : _checkRequirements,
              icon: Icon(Icons.refresh, color: fCyan),
            ),
          ],
        ),
        if (!wireguardInstalled)
          TextButton.icon(
            onPressed: busy ? null : _installWireGuard,
            icon: const Icon(Icons.download_for_offline_outlined, size: 14.4),
            label: const AppText('Встановити WireGuard'),
          ),
        if (wireguardInstalled && !administrator)
          TextButton.icon(
            onPressed: busy ? null : _restartAsAdministrator,
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 15.3),
            label: const AppText(
              'Запустити від адміністратора',
              style: TextStyle(fontSize: 12.6),
            ),
          ),
      ],
    ),
  );

  Widget fMetric(String label, String value, IconData icon, {Color? color}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Icon(icon, size: 13.5, color: fCyan),
            const SizedBox(width: 6.5),
            Expanded(
              child: AppText(
                label,
                style: TextStyle(color: fMuted, fontSize: 12.6),
              ),
            ),
            Flexible(
              child: AppText(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: color ?? fText,
                  fontSize: 12.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );

  String fElapsed() {
    if (!connected || connectedSince == null) return '—';
    final d = DateTime.now().difference(connectedSince!);
    String pad(int v) => v.toString().padLeft(2, '0');
    return '${pad(d.inHours)}:${pad(d.inMinutes.remainder(60))}:${pad(d.inSeconds.remainder(60))}';
  }

  Widget fTraffic() => Container(
    padding: const EdgeInsets.all(12.6),
    decoration: fBox(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.signal_cellular_alt_rounded, color: fCyan, size: 23.4),
            const SizedBox(width: 8.9),
            Expanded(
              child: AppText(
                'Поточне з’єднання',
                style: TextStyle(
                  color: fText,
                  fontSize: 16.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7.3),
        fMetric(
          'Статус',
          handshakeVerified
              ? 'Захищено'
              : connected
              ? 'Перевіряється'
              : 'Відключено',
          Icons.network_check_rounded,
          color: handshakeVerified
              ? palette.success
              : connected
              ? palette.warning
              : palette.danger,
        ),
        Divider(color: fBorder, height: 1),
        fMetric(
          'VPN IP-адреса',
          connected ? (vpnIpAddress ?? '—') : '—',
          Icons.public,
        ),
        Divider(color: fBorder, height: 1),
        fMetric(
          'Вхідний трафік',
          transfer == null ? '—' : formatBytes(transfer!.received),
          Icons.download_rounded,
        ),
        Divider(color: fBorder, height: 1),
        fMetric(
          'Вихідний трафік',
          transfer == null ? '—' : formatBytes(transfer!.sent),
          Icons.upload_rounded,
        ),
        Divider(color: fBorder, height: 1),
        ValueListenableBuilder<int>(
          valueListenable: elapsedTick,
          builder: (_, _, _) =>
              fMetric('Час з’єднання', fElapsed(), Icons.access_time_rounded),
        ),
        if (connected && transfer != null) ...[
          Divider(color: fBorder, height: 1),
          fMetric(
            'Завантаження',
            '${formatBytes(downloadRate)}/с',
            Icons.south_rounded,
          ),
          fMetric(
            'Віддача',
            '${formatBytes(uploadRate)}/с',
            Icons.north_rounded,
          ),
        ],
      ],
    ),
  );

  Widget fConnect() {
    final selectedNode = nodeId == null
        ? null
        : nodes.where((n) => n['id'] == nodeId).firstOrNull;
    final canToggle = connected || (loggedIn && selectedNode != null);
    final actionLabel = connected
        ? 'Відключити'
        : !loggedIn
        ? 'Увійти'
        : canToggle
        ? 'Підключити'
        : 'VPN-локації';
    final stateColor = handshakeVerified
        ? palette.success
        : connected
        ? palette.warning
        : palette.muted;
    final stateLabel = serviceStateUnknown
        ? 'СТАН VPN НЕВІДОМИЙ'
        : handshakeVerified
        ? 'VPN ПІДКЛЮЧЕНО'
        : connected
        ? 'ОЧІКУЄМО HANDSHAKE'
        : 'VPN ВІДКЛЮЧЕНО';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16.2, 18, 16.2),
      decoration: fBox(),
      child: Column(
        children: [
          fBadge(stateLabel, stateColor),
          const SizedBox(height: 13),
          Semantics(
            label: LanguageSettings.translate(
              Localizations.localeOf(context),
              actionLabel,
            ),
            button: true,
            enabled: !busy,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: busy
                    ? null
                    : canToggle
                    ? _toggle
                    : () => _navigate(loggedIn ? 1 : 2),
                customBorder: const CircleBorder(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  height: 194.4,
                  width: 194.4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: connected
                          ? [const Color(0xff0cbbe2), const Color(0xff105bd6)]
                          : [const Color(0xff90a9c7), const Color(0xff536e91)],
                    ),
                    border: Border.all(
                      color: connected
                          ? const Color(0xffd0f5ff)
                          : const Color(0xffdcf8ff),
                      width: 4,
                    ),
                  ),
                  child: Center(
                    child: busy
                        ? const SizedBox(
                            width: 30.6,
                            height: 30.6,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            handshakeVerified
                                ? Icons.check_rounded
                                : connected
                                ? Icons.hourglass_top_rounded
                                : Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 73.8,
                          ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16.2),
          Divider(color: fBorder, height: 1),
          const SizedBox(height: 8.1),
          Row(
            children: [
              Icon(Icons.public_rounded, color: fBlue, size: 20.7),
              const SizedBox(width: 8.1),
              Expanded(
                child: loggedIn && selectedNode != null
                    ? Material(
                        color: fRow,
                        borderRadius: BorderRadius.circular(10.8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10.8),
                          onTap: busy ? null : _openLocationPicker,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9.9,
                              vertical: 9,
                            ),
                            child: Row(
                              children: [
                                nodeFlag(selectedNode, width: 24.3),
                                const SizedBox(width: 8.1),
                                Expanded(
                                  child: Text(
                                    displayCountry(selectedNode),
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: fText,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                qualityIndicator(selectedNode),
                                const SizedBox(width: 5.7),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: fBlue,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : AppText(
                        loggedIn
                            ? 'Сервери відсутні'
                            : 'Увійдіть для вибору сервера',
                        style: TextStyle(color: fMuted, fontSize: 12.6),
                      ),
              ),
              const SizedBox(width: 6.5),
              OutlinedButton.icon(
                onPressed: connected || busy || nodes.isEmpty
                    ? null
                    : _selectFastest,
                icon: const Icon(Icons.bolt_rounded, size: 15.3),
                label: const AppText(
                  'Автовибір',
                  style: TextStyle(fontSize: 12.6),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(130, 44),
                  foregroundColor: fBlue,
                  side: BorderSide(color: palette.border, width: 1.3),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11.7,
                    vertical: 9.9,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget fAlert() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13.5, vertical: 10.8),
    decoration: BoxDecoration(
      color: palette.dangerSurface,
      border: Border.all(color: palette.danger),
      borderRadius: BorderRadius.circular(11.7),
    ),
    child: Row(
      children: [
        Icon(Icons.error_outline, color: palette.danger),
        const SizedBox(width: 9.7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                LanguageSettings.translate(
                  Localizations.localeOf(context),
                  error ?? '',
                ),
                style: TextStyle(color: fText, fontSize: 13.5),
              ),
              if (error?.contains('Акаунт заблоковано') ?? false) ...[
                const SizedBox(height: 5),
                AppText(
                  'Для підключення адміністратор має розблокувати акаунт у панелі KlyxVPN.',
                  style: TextStyle(color: fMuted, fontSize: 12.6),
                ),
              ],
            ],
          ),
        ),
        IconButton(
          onPressed: () => setState(() => error = null),
          tooltip: 'Закрити',
          icon: Icon(Icons.close, color: palette.danger),
        ),
      ],
    ),
  );

  Widget fHome() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        'Захищене підключення',
        style: TextStyle(
          color: fText,
          fontWeight: FontWeight.w900,
          fontSize: 24.3,
        ),
      ),
      const SizedBox(height: 4),
      AppText(
        'Твій VPN — безпека, приватність та свобода в інтернеті',
        style: TextStyle(color: fMuted, fontSize: 13.5),
      ),
      const SizedBox(height: 10.5),
      LayoutBuilder(
        builder: (context, constraints) {
          final left = Column(
            children: [
              fConnect(),
              const SizedBox(height: 8.1),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13.5,
                  vertical: 9.9,
                ),
                decoration: fBox(),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: fBlue, size: 18),
                    const SizedBox(width: 7.3),
                    Expanded(
                      child: AppText(
                        'VPN \u0437\u0430\u0445\u0438\u0449\u0435\u043d\u043e \u043b\u0438\u0448\u0435 \u043f\u0456\u0441\u043b\u044f \u043f\u0456\u0434\u0442\u0432\u0435\u0440\u0434\u0436\u0435\u043d\u043d\u044f handshake.',
                        style: TextStyle(color: fMuted, fontSize: 12.6),
                      ),
                    ),
                    if (!loggedIn)
                      TextButton(
                        onPressed: () => _navigate(2),
                        child: AppText(
                          installationPending
                              ? '\u0410\u043a\u0442\u0438\u0432\u0430\u0446\u0456\u044f'
                              : '\u0423\u0432\u0456\u0439\u0442\u0438',
                          style: const TextStyle(fontSize: 12.6),
                        ),
                      ),
                  ],
                ),
              ),
              if (!loggedIn && !installationPending) ...[
                const SizedBox(height: 8.1),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.6,
                    vertical: 10.8,
                  ),
                  decoration: fBox(),
                  child: Row(
                    children: [
                      Icon(
                        Icons.card_giftcard_rounded,
                        color: fBlue,
                        size: 22.5,
                      ),
                      const SizedBox(width: 8.1),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              'Створи акаунт KlyxVPN',
                              style: TextStyle(
                                color: fText,
                                fontSize: 12.6,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            AppText(
                              'Створи акаунт за email за кілька кроків',
                              style: TextStyle(color: fMuted, fontSize: 10.8),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6.5),
                      FilledButton(
                        onPressed: busy ? null : _registerEmail,
                        child: const AppText('Реєстрація'),
                      ),
                    ],
                  ),
                ),
              ],
              if (error != null) ...[const SizedBox(height: 8.1), fAlert()],
            ],
          );
          final right = Column(
            children: [fSystem(), const SizedBox(height: 8.1), fTraffic()],
          );
          if (constraints.maxWidth < 760) {
            return Column(children: [left, const SizedBox(height: 8.1), right]);
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: left),
              const SizedBox(width: 9.7),
              Expanded(flex: 5, child: right),
            ],
          );
        },
      ),
    ],
  );

  // Unified compact presentation on the inner desktop pages.
  // Do not shrink the outer window, navigation menu or primary VPN control.
  Widget compactInnerPage(Widget child) {
    final media = MediaQuery.of(context);
    return Theme(
      data: Theme.of(context).copyWith(
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: MediaQuery(
        key: const ValueKey<String>('klyx-inner-85-percent'),
        data: media.copyWith(
          textScaler: TextScaler.linear(media.textScaler.scale(1.0) * 0.85),
        ),
        child: child,
      ),
    );
  }

  Widget fPage(String title, String subtitle, Widget content) =>
      compactInnerPage(
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 684),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  title,
                  style: TextStyle(
                    color: fText,
                    fontSize: 16.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                AppText(
                  subtitle,
                  style: TextStyle(color: fMuted, fontSize: 10.8),
                ),
                const SizedBox(height: 8.1),
                content,
                if (error != null) ...[const SizedBox(height: 8.1), fAlert()],
              ],
            ),
          ),
        ),
      );

  Widget fAuthCard({
    String subtitle = 'Увійдіть, щоб керувати своїми VPN-серверами',
  }) => Container(
    padding: const EdgeInsets.all(16.2),
    decoration: fBox(),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: fRow,
            borderRadius: BorderRadius.circular(10.8),
          ),
          child: Icon(Icons.lock_person_outlined, color: fCyan, size: 23.4),
        ),
        const SizedBox(width: 11.3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                installationPending
                    ? 'Профіль очікує активації'
                    : 'Потрібен вхід у KlyxVPN',
                style: TextStyle(
                  color: fText,
                  fontSize: 16.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              AppText(
                installationPending
                    ? 'Профіль збережено. Адміністратор має схвалити його в білінгу '
                          'або перевірити обмеження доступу. Повторна перевірка '
                          'не створює новий акаунт.'
                    : subtitle,
                style: TextStyle(color: fMuted, fontSize: 12.6),
              ),
              if (installationPending && installationLookupCode != null) ...[
                const SizedBox(height: 8.1),
                Wrap(
                  spacing: 9,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppText(
                      'Код профілю в білінгу:',
                      style: TextStyle(color: fMuted, fontSize: 12.6),
                    ),
                    SelectableText(
                      installationLookupCode!,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        color: fText,
                        fontSize: 12.6,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 9.7),
              Wrap(
                spacing: 8.1,
                runSpacing: 5.4,
                children: [
                  FilledButton.icon(
                    onPressed: busy ? null : _login,
                    icon: const Icon(Icons.login, size: 15.3),
                    label: const AppText('Увійти в акаунт'),
                  ),
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : installationPending
                        ? _newAccount
                        : _registerEmail,
                    icon: Icon(
                      installationPending
                          ? Icons.refresh
                          : Icons.person_add_alt_1,
                      size: 15.3,
                    ),
                    label: AppText(
                      installationPending
                          ? 'Перевірити активацію'
                          : 'Зареєструватися за email',
                    ),
                  ),
                  if (installationPending)
                    TextButton.icon(
                      onPressed: busy ? null : _registerEmail,
                      icon: const Icon(Icons.alternate_email, size: 15.3),
                      label: const AppText('Реєстрація за email'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget fEmptyLocations() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 21.6),
    decoration: fBox(),
    child: Row(
      children: [
        Icon(Icons.public_off_rounded, color: fCyan, size: 27),
        const SizedBox(width: 11.3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Доступних VPN-серверів поки немає',
                style: TextStyle(
                  color: fText,
                  fontSize: 14.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              AppText(
                'Оновіть перелік або перевірте доступ до серверів у білінгу.',
                style: TextStyle(color: fMuted, fontSize: 12.6),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: busy ? null : _loadNodes,
          icon: const Icon(Icons.refresh, size: 16.2),
          label: const AppText('Оновити'),
        ),
      ],
    ),
  );

  Widget fLocations() {
    final filteredNodes = LocationSearch.filter(
      nodes,
      locationSearch,
      displayName: displayCountry,
    );
    return fPage(
      'VPN-локації',
      'Оберіть сервер зі списку доступних для вашого акаунта',
      !loggedIn
          ? fAuthCard(
              subtitle: 'Авторизуйтесь, щоб завантажити список локацій.',
            )
          : nodes.isEmpty
          ? fEmptyLocations()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppText(
                      'Доступно: ${nodes.length}',
                      style: TextStyle(color: fMuted, fontSize: 12.6),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: busy ? null : _loadNodes,
                      icon: const Icon(Icons.refresh, size: 15.3),
                      label: const AppText('Оновити сервери'),
                    ),
                  ],
                ),
                const SizedBox(height: 5.7),
                TextField(
                  key: const ValueKey<String>('locations-search'),
                  onChanged: (text) => setState(() => locationSearch = text),
                  style: TextStyle(color: fText, fontSize: 13.0),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: LocationSearch.hint(
                      Localizations.localeOf(context),
                    ),
                    hintStyle: TextStyle(color: fMuted, fontSize: 12.6),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: fMuted,
                      size: 19,
                    ),
                    filled: true,
                    fillColor: fPanel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: fBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                if (filteredNodes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      LocationSearch.empty(Localizations.localeOf(context)),
                      style: TextStyle(color: fMuted, fontSize: 12.6),
                    ),
                  ),
                for (final node in filteredNodes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7.2),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12.6),
                        onTap: connected || busy || !NodeAccess.canChoose(node)
                            ? null
                            : () => setState(() {
                                nodeId = node['id']?.toString();
                                currentPage = 0;
                              }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14.4,
                            vertical: 10.8,
                          ),
                          decoration: fBox().copyWith(
                            color: nodeId == node['id']
                                ? palette.selected
                                : fPanel,
                            border: Border.all(
                              color: nodeId == node['id'] ? fCyan : fBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              nodeFlag(node, width: 27),
                              const SizedBox(width: 9.7),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      displayCountry(node),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: fText,
                                        fontSize: 14.4,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    AppText(
                                      NodeAccess.canChoose(node)
                                          ? 'UDP ${node['port'] ?? '—'}'
                                          : NodeAccess.message(
                                              node,
                                              Localizations.localeOf(context),
                                            ),
                                      style: TextStyle(
                                        color: fMuted,
                                        fontSize: 12.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 10.8),
                                child: Tooltip(
                                  message:
                                      serverLatencies[node['id']?.toString()] ==
                                          null
                                      ? 'ICMP може бути заблокований на сервері'
                                      : 'Затримка ICMP, оновлюється автоматично',
                                  child: Text(
                                    latencyText(node),
                                    style: TextStyle(
                                      color:
                                          serverLatencies[node['id']
                                                  ?.toString()] ==
                                              null
                                          ? fMuted
                                          : fCyan,
                                      fontSize: 12.6,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              Icon(
                                !NodeAccess.canChoose(node)
                                    ? Icons.lock_outline_rounded
                                    : nodeId == node['id']
                                    ? Icons.check_circle
                                    : Icons.chevron_right,
                                color: fCyan,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget fProfileLine(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5.4),
    child: Row(
      children: [
        Icon(icon, size: 15.3, color: fCyan),
        const SizedBox(width: 8.1),
        SizedBox(
          width: 103.5,
          child: AppText(
            label,
            style: TextStyle(color: fMuted, fontSize: 12.6),
          ),
        ),
        Expanded(
          child: AppText(value, style: TextStyle(color: fText, fontSize: 13.5)),
        ),
      ],
    ),
  );

  Widget fLoggedInCard() {
    final email = accountData?['email']?.toString().trim();
    final user =
        accountData?['client_id']?.toString().trim() ??
        accountData?['username']?.toString().trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15.3),
      decoration: fBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: palette.success,
                size: 22.5,
              ),
              const SizedBox(width: 9.7),
              Expanded(
                child: AppText(
                  'Акаунт підключено',
                  style: TextStyle(
                    color: fText,
                    fontSize: 15.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.1),
          if (email != null && email.isNotEmpty)
            fProfileLine(Icons.email_outlined, 'Пошта', email),
          if (user != null && user.isNotEmpty)
            fProfileLine(Icons.person_outline, 'ID клієнта', user),
          if ((email == null || email.isEmpty) &&
              (user == null || user.isEmpty))
            AppText(
              'Профіль завантажується або сервер не надав дані.',
              style: TextStyle(color: fMuted, fontSize: 12.6),
            ),
          const SizedBox(height: 8.1),
          Wrap(
            spacing: 9,
            runSpacing: 5,
            children: [
              OutlinedButton.icon(
                onPressed: busy ? null : _refreshAccount,
                icon: const Icon(Icons.refresh, size: 16.2),
                label: const AppText('Оновити профіль'),
              ),
              OutlinedButton.icon(
                onPressed: busy || connected
                    ? null
                    : () => _run(() async {
                        await _persistDesired(false);
                        await api.logout();
                        billingStatus = null;
                        userInvoices = [];
                        tariffPlans = [];
                        accountData = null;
                        loggedIn = false;
                        _applyShieldAccess(false);
                        nodes = [];
                        nodeId = null;
                        currentPage = 0;
                      }),
                icon: const Icon(Icons.logout, size: 16.2),
                label: const AppText('Вийти'),
              ),
            ],
          ),
          if (connected)
            Padding(
              padding: const EdgeInsets.only(top: 5.4),
              child: AppText(
                'Перед виходом відключіть VPN.',
                style: TextStyle(color: fMuted, fontSize: 12.6),
              ),
            ),
        ],
      ),
    );
  }

  Widget fAccount() => fPage(
    'Мій акаунт',
    'Доступ до серверів і керування обліковим записом',
    loggedIn
        ? fLoggedInCard()
        : fAuthCard(
            subtitle:
                'Увійдіть у наявний акаунт або створіть профіль пристрою.',
          ),
  );

  Widget fSettingsDiagnostics() => Container(
    padding: const EdgeInsets.all(12.6),
    decoration: fBox(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.monitor_heart_outlined, color: fCyan, size: 19.8),
            const SizedBox(width: 7.3),
            Expanded(
              child: AppText(
                'Стан комп’ютера',
                style: TextStyle(
                  color: fText,
                  fontSize: 15.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6.5),
        fState(
          Icons.security,
          'WireGuard',
          wireguardInstalled ? 'Встановлено' : 'Відсутній',
          wireguardInstalled ? palette.success : palette.danger,
        ),
        fState(
          Icons.admin_panel_settings_outlined,
          'Адміністратор',
          administrator ? 'Доступний' : 'Недоступний',
          administrator ? palette.success : palette.danger,
        ),
        fState(
          Icons.lan_rounded,
          'VPN-служба',
          connected ? 'Запущена' : 'Вимкнена',
          connected ? palette.success : fMuted,
        ),
        const SizedBox(height: 6.5),
        OutlinedButton.icon(
          onPressed: busy ? null : _checkRequirements,
          icon: const Icon(Icons.refresh, size: 16.2),
          label: const AppText('Повторити перевірку'),
        ),
      ],
    ),
  );

  Widget fSettingsActions() => Container(
    padding: const EdgeInsets.all(12.6),
    decoration: fBox(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.build_circle_outlined, color: fCyan, size: 20.7),
            const SizedBox(width: 7.3),
            Expanded(
              child: AppText(
                'Системні дії',
                style: TextStyle(
                  color: fText,
                  fontSize: 15.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9.7),
        AppText(
          'Для роботи VPN потрібні офіційний WireGuard '
          'і права адміністратора.',
          style: TextStyle(color: fMuted, fontSize: 12.6, height: 1.4),
        ),
        const SizedBox(height: 9.7),
        OutlinedButton.icon(
          onPressed: busy || wireguardInstalled ? null : _installWireGuard,
          icon: const Icon(Icons.download_for_offline_outlined, size: 16.2),
          label: AppText(
            wireguardInstalled
                ? 'WireGuard встановлено'
                : 'Встановити WireGuard',
          ),
        ),
        if (!administrator)
          Padding(
            padding: const EdgeInsets.only(top: 8.1),
            child: OutlinedButton.icon(
              onPressed: busy ? null : _restartAsAdministrator,
              icon: const Icon(Icons.admin_panel_settings_outlined, size: 16.2),
              label: const AppText('Запустити від адміністратора'),
            ),
          ),
        const SizedBox(height: 12.2),
        Divider(color: fBorder),
        const SizedBox(height: 7.3),
        if (connected && tunnelHealth == TunnelHealth.stalled)
          AppText(
            'VPN: handshake не підтверджено. Перепідключіться вручну.',
            style: TextStyle(color: fMuted, fontSize: 12.6, height: 1.4),
          ),
        SelectableText(
          r'%LOCALAPPDATA%\KlyxVPN\Diagnostics\KlyxVPN.log',
          style: TextStyle(color: fMuted, fontSize: 11),
        ),
        Material(
          color: fPanel,
          child: SwitchListTile.adaptive(
            title: const AppText('Автоматичне перепідключення'),
            subtitle: const AppText(
              'Відновлювати VPN лише після вашого підключення, поки KlyxVPN працює.',
            ),
            contentPadding: EdgeInsets.zero,
            value: autoReconnect,
            onChanged: busy ? null : _setAutoReconnect,
          ),
        ),
        AppText(
          'Kill Switch: захист під час роботи тунелю; після зупинки служби не гарантований.',
          style: TextStyle(color: fMuted, fontSize: 12.6, height: 1.4),
        ),
      ],
    ),
  );

  Widget fLanguageCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12.6, vertical: 8.1),
    decoration: fBox(),
    child: Row(
      children: [
        Icon(Icons.translate_rounded, color: fCyan, size: 18),
        const SizedBox(width: 8.1),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Мова інтерфейсу',
                style: TextStyle(
                  color: fText,
                  fontSize: 14.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              AppText(
                'Автоматично визначається за мовою Windows',
                style: TextStyle(color: fMuted, fontSize: 12.6),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10.5),
        DropdownButton<String>(
          value: LanguageSettings.selected.value,
          dropdownColor: fPanel,
          underline: const SizedBox.shrink(),
          items: const [
            DropdownMenuItem(value: 'system', child: AppText('Як у системі')),
            DropdownMenuItem(value: 'uk', child: Text('Українська')),
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'ru', child: Text('Русский')),
            DropdownMenuItem(value: 'pl', child: Text('Polski')),
            DropdownMenuItem(value: 'nl', child: Text('Nederlands')),
          ],
          onChanged: (value) async {
            if (value == null) return;
            await LanguageSettings.setLanguage(value);
            if (mounted) setState(() {});
          },
        ),
      ],
    ),
  );

  Widget fThemeCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12.6, vertical: 8.1),
    decoration: fBox(),
    child: Row(
      children: [
        Icon(Icons.contrast_rounded, color: fCyan, size: 18),
        const SizedBox(width: 8.1),
        Expanded(
          child: AppText(
            'Тема оформлення',
            style: TextStyle(
              color: fText,
              fontSize: 14.4,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DropdownButton<ThemeMode>(
          key: const ValueKey("theme-selector"),
          value: KlyxThemeSettings.selected.value,
          dropdownColor: fPanel,
          underline: const SizedBox.shrink(),
          items: const [
            DropdownMenuItem(value: ThemeMode.light, child: AppText('Світла')),
            DropdownMenuItem(value: ThemeMode.dark, child: AppText('Темна')),
            DropdownMenuItem(
              value: ThemeMode.system,
              child: AppText('Як у системі'),
            ),
          ],
          onChanged: (value) async {
            if (value != null) await KlyxThemeSettings.setMode(value);
          },
        ),
      ],
    ),
  );

  Future<void> _setMultiHop(bool value) async {
    await _run(() async {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setBool(MultiHopProfile.preferenceKey, value)) {
        throw StateError('Не вдалося зберегти налаштування MultiHop.');
      }
      multiHop = value;
    });
  }

  Widget fMultiHopSettings() => Card(
    child: SwitchListTile(
      secondary: const Icon(Icons.alt_route_rounded),
      title: const AppText('MultiHop VPN'),
      subtitle: Text(
        _shieldLabel(
          'Польща → Нідерланди. Зміна діє після перепідключення.',
          'Poland to Netherlands. Applies after reconnecting.',
          'Польша → Нидерланды. Изменение действует после переподключения.',
        ),
      ),
      value: multiHop,
      onChanged: busy || !loggedIn ? null : _setMultiHop,
    ),
  );

  String _shieldLabel(String uk, String en, String ru) {
    final lang = Localizations.localeOf(context).languageCode;
    return lang == 'uk'
        ? uk
        : lang == 'ru'
        ? ru
        : en;
  }

  Widget fSettings() => fPage(
    'Налаштування',
    'Стан VPN-компонентів та інструменти діагностики',
    Column(
      children: [
        fLanguageCard(),
        const SizedBox(height: 8.1),
        fThemeCard(),
        const SizedBox(height: 8.1),
        fMultiHopSettings(),
        const SizedBox(height: 8.1),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 800) {
              return Column(
                children: [
                  fSettingsDiagnostics(),
                  const SizedBox(height: 8.1),
                  fSettingsActions(),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: fSettingsDiagnostics()),
                const SizedBox(width: 8.1),
                Expanded(child: fSettingsActions()),
              ],
            );
          },
        ),
        const SizedBox(height: 8.1),
      ],
    ),
  );

  Widget fAboutInfo(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5.4),
    child: Row(
      children: [
        SizedBox(
          width: 100.8,
          child: AppText(
            label,
            style: TextStyle(color: fMuted, fontSize: 12.6),
          ),
        ),
        Expanded(
          child: SelectableText(
            LanguageSettings.translate(Localizations.localeOf(context), value),
            style: TextStyle(color: fText, fontSize: 12.6),
          ),
        ),
      ],
    ),
  );

  Widget fTariffs() => fPage(
    'Тарифи',
    'Оберіть тариф і перевіряйте термін дії своєї підписки',
    TariffsPage(
      livePricing: true,
      plans: tariffPlans,
      loggedIn: loggedIn,
      loading: tariffsLoading,
      processing: busy,
      subscription: billingStatus?['subscription'] is Map
          ? (billingStatus!['subscription'] as Map).cast<String, dynamic>()
          : null,
      notice: tariffNotice,
      error: tariffError,
      onRefresh: _loadBilling,
      onSelect: _createInvoice,
      onRegister: _registerEmail,
    ),
  );

  Future<void> _checkManagedRelease() async {
    final locale = Localizations.localeOf(context);
    final service = ManagedWindowsRelease();
    final future = service.check(locale.languageCode);
    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const AppText('Оновлення KlyxVPN'),
          content: SizedBox(
            width: 306,
            child: FutureBuilder<ManagedWindowsStatus>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    heightFactor: 2,
                    child: CircularProgressIndicator(),
                  );
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return const AppText('Не вдалося перевірити канал оновлень.');
                }
                final status = snapshot.requireData;
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        !status.releaseAvailable
                            ? 'У каналі Beta ще немає опублікованої збірки.'
                            : status.latestVersion == null
                            ? 'Канал не повідомив версію релізу.'
                            : status.updateAvailable
                            ? 'Доступна нова збірка KlyxVPN.'
                            : 'У вас актуальна збірка KlyxVPN.',
                      ),
                      if (status.latestVersion case final version?)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('$installedWindowsVersion → $version'),
                        ),
                      if (status.downloadUrl case final url?)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.download_outlined),
                            label: const AppText('Завантажити оновлення'),
                            onPressed: () async {
                              try {
                                await Process.start('explorer.exe', [
                                  url.toString(),
                                ], runInShell: false);
                              } catch (_) {
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: AppText(
                                        'Не вдалося відкрити посилання на оновлення.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                        )
                      else if (status.updateAvailable && !status.maintenance)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: AppText(
                            'Посилання на інсталятор ще недоступне.',
                          ),
                        ),
                      if (status.maintenance)
                        const Padding(
                          padding: EdgeInsets.only(top: 9),
                          child: AppText('Технічне обслуговування'),
                        ),
                      if (status.message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 9),
                          child: Text(status.message),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const AppText('Закрити'),
            ),
          ],
        ),
      );
    } finally {
      service.dispose();
    }
  }

  Widget fAbout() => fPage(
    'Про KlyxVPN',
    'Інформація про поточну збірку та VPN-компоненти',
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14.4),
          decoration: fBox(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10.8),
                decoration: BoxDecoration(
                  color: fRow,
                  borderRadius: BorderRadius.circular(11.7),
                ),
                child: Icon(Icons.shield_rounded, color: fCyan, size: 24.3),
              ),
              const SizedBox(width: 11.3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'KlyxVPN Windows',
                      style: TextStyle(
                        color: fText,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4.9),
                    AppText(
                      'Світла Windows-версія VPN-клієнта '
                      'у стилі мобільного KlyxVPN.',
                      style: TextStyle(color: fMuted, fontSize: 12.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9.7),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12.6),
          decoration: fBox(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Відомості про застосунок',
                style: TextStyle(
                  color: fText,
                  fontSize: 16.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8.1),
              fAboutInfo('Версія', '0.5.30'),
              fAboutInfo('Платформа', 'Windows'),
              fAboutInfo('VPN-ядро', 'WireGuard'),
              fAboutInfo('API', KlyxApi.baseUrl),
              fAboutInfo(
                'WireGuard',
                wireguardInstalled ? 'Встановлено' : 'Не встановлено',
              ),
              fAboutInfo('VPN-тестування', 'Підключення ще не підтверджено'),
              Divider(color: fBorder),
              const SizedBox(height: 6.5),
              Wrap(
                spacing: 9,
                runSpacing: 7.2,
                children: [
                  OutlinedButton.icon(
                    onPressed: _openKlyxWebsite,
                    icon: const Icon(Icons.open_in_new, size: 15.3),
                    label: const AppText('Відкрити сайт'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _openWireGuardInstall,
                    icon: const Icon(Icons.security_outlined, size: 15.3),
                    label: const AppText('Сайт WireGuard'),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('managed_release_check'),
                    onPressed: _checkManagedRelease,
                    icon: const Icon(Icons.system_update_alt, size: 15.3),
                    label: const AppText('Перевірити оновлення'),
                  ),
                ],
              ),
              const SizedBox(height: 8.1),
              AppText(
                'Оновлення перевіряються вручну. Автоматичне встановлення вимкнено.',
                style: TextStyle(color: fMuted, fontSize: 12.6),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Future<void> _openKlyxWebsite() async {
    try {
      await Process.start('explorer.exe', [KlyxApi.baseUrl], runInShell: false);
    } catch (_) {
      if (mounted) setState(() => error = 'Не вдалося відкрити сайт KlyxVPN.');
    }
  }

  /// Installs the official WireGuard package only after user confirmation and UAC.
  /// WireGuard itself handles the signed Windows driver and tunnel service.
  Future<void> _installWireGuard() async {
    if (!Platform.isWindows || busy) return;
    if (wireguardInstalled) {
      await _checkRequirements();
      return;
    }
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('Встановити WireGuard для Windows?'),
        content: const AppText(
          'KlyxVPN використовує офіційний WireGuard для створення VPN-тунелю. '
          'Windows запросить дозвіл адміністратора (UAC). '
          'Буде встановлено пакет WireGuard.WireGuard через Windows Package Manager. '
          'Це не підключить VPN автоматично.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('Встановити'),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      // All command components are constants, never sourced from the server.
      // Start-Process -Verb RunAs explicitly requires Windows UAC consent.
      const psCommand = r'''
$ErrorActionPreference = 'Stop'
$winget = (Get-Command winget.exe -ErrorAction Stop).Source
$arguments = 'install --id WireGuard.WireGuard --exact --source winget --accept-package-agreements --accept-source-agreements --silent'
$process = Start-Process -FilePath $winget -ArgumentList $arguments -Verb RunAs -Wait -PassThru
exit $process.ExitCode
''';
      final result = await Process.run('powershell.exe', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        psCommand,
      ], runInShell: false).timeout(const Duration(minutes: 8));
      if (result.exitCode != 0) {
        throw StateError(
          'Встановлення перервано або Windows Package Manager повернув помилку.',
        );
      }
      await vpn.checkInstalled();
      await _checkRequirements();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: AppText(
              'WireGuard встановлено. Перевір стан системи та права адміністратора.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error =
              'Не вдалося встановити WireGuard автоматично. '
              'Скористайся офіційним інсталятором на wireguard.com/install '
              'та натисни повторну перевірку.';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const AppText(
              'Автоматичне встановлення WireGuard не завершилось.',
            ),
            action: SnackBarAction(
              label: 'Офіційний сайт',
              onPressed: _openWireGuardInstall,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _openWireGuardInstall() async {
    try {
      await Process.start('explorer.exe', [
        'https://www.wireguard.com/install/',
      ], runInShell: false);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Не вдалося відкрити сторінку встановлення WireGuard.',
        );
      }
    }
  }

  // Responsive viewport layout; no reference resolution or scaling box.
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: palette.dark
        ? const Color(0xff111a33)
        : const Color(0xfff0f3ff),
    body: LayoutBuilder(
      builder: (context, bounds) {
        final band = bounds.maxWidth >= 980
            ? 2
            : bounds.maxWidth >= _menuExpandWidth
            ? 1
            : 0;
        // Reset the manual override only when crossing a size breakpoint.
        // Page navigation and ordinary resizes within a band keep the choice.
        if (_menuWidthBand != band) {
          _menuWidthBand = band;
          _compactMenuExpanded = null;
        }
        final expanded = _compactMenuExpanded ?? band >= 1;
        return SizedBox(
          // pastel-fullbleed-v2: fill the entire real Windows client area.
          width: bounds.maxWidth,
          height: bounds.maxHeight,
          child: CustomPaint(
            painter: KlyxPastelBackground(dark: palette.dark),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bounds.maxWidth >= 980)
                  pastelSidebar()
                else
                  pastelCompactRail(expanded: expanded),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, contentBounds) {
                      const padding = EdgeInsets.fromLTRB(18, 15.3, 18, 13.5);
                      return SingleChildScrollView(
                        key: ValueKey<int>(currentPage),
                        padding: padding,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight:
                                (contentBounds.maxHeight - padding.vertical)
                                    .clamp(0.0, double.infinity),
                          ),
                          child: Align(
                            alignment: currentPage == 0
                                ? Alignment.center
                                : Alignment.topCenter,
                            child: ConstrainedBox(
                              key: const ValueKey('pastel-centered-content'),
                              constraints: const BoxConstraints(maxWidth: 837),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (currentPage == 0)
                                    pastelHome()
                                  else if (currentPage == 6)
                                    pastelStatistics()
                                  else if (currentPage == 1)
                                    fLocations()
                                  else if (currentPage == 2)
                                    fAccount()
                                  else if (currentPage == 3)
                                    fSettings()
                                  else if (currentPage == 5)
                                    fTariffs()
                                  else
                                    fAbout(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  @override
  void dispose() {
    KlyxTray.instance.toggleConnection = null;
    KlyxTray.instance.openSettings = null;
    timer?.cancel();
    latencyTimer?.cancel();
    clockTimer?.cancel();
    elapsedTick.dispose();
    if (widget.api == null) api.dispose();
    super.dispose();
  }
}
