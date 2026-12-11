import 'dart:io';

import 'tunnel_diagnostics.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'multihop_profile.dart';

/// Thin adapter to OFFICIAL WireGuard for Windows service mode.
///
/// The client must be run elevated when managing the service. The WireGuard
/// installation is separate and mandatory; this app does NOT bundle a driver.
class WindowsWireGuard {
  WindowsWireGuard({
    FlutterSecureStorage? storage,
    Future<String> Function(String, [String?])? keyCommand,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       // ignore: prefer_initializing_formals
       _keyCommand = keyCommand;

  final Future<String> Function(String, [String?])? _keyCommand;

  final FlutterSecureStorage _storage;
  static const serviceName = r'WireGuardTunnel$KlyxVPN';
  static const privateKeyName = 'klyx_windows_wg_private_v1';

  String get installFolder =>
      Platform.environment['ProgramFiles'] ?? r'C:\Program Files';
  String get wireguardExe => '$installFolder\\WireGuard\\wireguard.exe';
  String get wgExe => '$installFolder\\WireGuard\\wg.exe';

  Future<void> checkInstalled() async {
    if (!Platform.isWindows) {
      throw StateError('WireGuard доступний лише на Windows.');
    }
    if (!await File(wireguardExe).exists() || !await File(wgExe).exists()) {
      throw StateError(
        'Встанови офіційний WireGuard for Windows перед підключенням.',
      );
    }
  }

  /// High-integrity token is required to install or remove a tunnel service.
  /// Checking a well-known integrity SID works on localized Windows editions.
  static bool hasElevatedToken(String groups) =>
      RegExp(r'S-1-16-(?:12288|16384)(?![0-9])').hasMatch(groups);

  Future<void> checkAdministrator() async {
    final result = await Process.run('whoami.exe', [
      '/groups',
      '/fo',
      'csv',
      '/nh',
    ], runInShell: false).timeout(const Duration(seconds: 10));
    if (result.exitCode != 0 || !hasElevatedToken(result.stdout.toString())) {
      throw StateError(
        'Для керування VPN-службою запусти KlyxVPN від адміністратора.',
      );
    }
  }

  Future<String> _runWgKey(String command, [String? input]) async {
    await checkInstalled();
    final proc = await Process.start(wgExe, [command], runInShell: false);
    if (input != null) proc.stdin.write('$input\n');
    await proc.stdin.flush();
    proc.stdin.close();
    final result = await proc.stdout
        .transform(const SystemEncoding().decoder)
        .join()
        .timeout(const Duration(seconds: 10));
    await proc.stderr.drain<void>();
    if (await proc.exitCode != 0 ||
        !RegExp(r'^[A-Za-z0-9+/]{43}=$').hasMatch(result.trim())) {
      throw StateError('WireGuard не зміг підготувати ключ пристрою.');
    }
    return result.trim();
  }

  static String accountKeyName(String accountId) {
    if (!RegExp(r'^[A-Za-z0-9_-]{1,80}$').hasMatch(accountId)) {
      throw StateError('Не вдалося перевірити акаунт.');
    }
    return '${privateKeyName}_account_$accountId';
  }

  Future<({String privateKey, String publicKey})> keys({
    required String accountId,
    required Iterable<String> registeredKeys,
  }) async {
    final name = accountKeyName(accountId);
    final run = _keyCommand ?? _runWgKey;
    var privateKey = await _storage.read(key: name);
    if (privateKey == null) {
      // Migrate the old global key ONLY when this authenticated account
      // already owns its public key. Never transfer another user's peer.
      final legacy = await _storage.read(key: privateKeyName);
      if (legacy != null && RegExp(r'^[A-Za-z0-9+/]{43}=$').hasMatch(legacy)) {
        final public = await run('pubkey', legacy);
        if (registeredKeys.contains(public)) privateKey = legacy;
      }
      privateKey ??= await run('genkey');
      await _storage.write(key: name, value: privateKey);
    }
    final publicKey = await run('pubkey', privateKey);
    return (privateKey: privateKey, publicKey: publicKey);
  }

  /// Use the numeric Windows service state: RUNNING is state 4. Do not
  /// depend on the language of the displayed status (e.g. localized Windows).
  static int? parseServiceState(String output) {
    final match = RegExp(
      r'^\s*(?:STATE|СТАН|СОСТОЯНИЕ|STAN|STATUS|TOESTAND)\s*:\s*([1-7])(?:\s|$)',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(output);
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  static bool parseServiceRunning(String output) =>
      parseServiceState(output) == 4;

  Future<int?> queryServiceState() async {
    if (!Platform.isWindows) return null;
    final service = await Process.run('sc.exe', [
      'query',
      serviceName,
    ], runInShell: false).timeout(const Duration(seconds: 8));
    if (service.exitCode == 1060) return null;
    if (service.exitCode != 0) {
      throw StateError('Не вдалося перевірити VPN-службу.');
    }
    final state = parseServiceState(service.stdout.toString());
    if (state == null) throw StateError('Невідомий стан VPN-служби.');
    return state;
  }

  Future<bool> isConnected() async {
    final state = await queryServiceState();
    if (state == null || state == 1) return false;
    if (state == 4) return true;
    throw StateError('VPN-служба змінює стан.');
  }

  /// WireGuard's installer may finish before the Windows Service Control
  /// Manager reports RUNNING. Avoid a spurious error for a starting tunnel.
  static Future<bool> waitForRunning(
    Future<bool> Function() check, {
    Duration timeout = const Duration(seconds: 12),
    Duration retryInterval = const Duration(milliseconds: 400),
  }) async {
    final clock = Stopwatch()..start();
    do {
      if (await check()) return true;
      if (clock.elapsed >= timeout) return false;
      await Future<void>.delayed(retryInterval);
    } while (true);
  }

  /// Restore the interface IPv4 and service start time after a UI relaunch.
  /// Read-only commands: no changes to the WireGuard tunnel or credentials.
  static ({String? ip, DateTime? started}) parseTunnelDetails(String output) {
    String? ip;
    DateTime? started;
    for (final line in output.split(RegExp(r'[\r\n]+'))) {
      if (line.startsWith('IP=')) {
        final candidate = InternetAddress.tryParse(line.substring(3).trim());
        if (candidate?.type == InternetAddressType.IPv4) {
          ip = candidate!.address;
        }
      } else if (line.startsWith('START=')) {
        final candidate = DateTime.tryParse(line.substring(6).trim());
        if (candidate != null && !candidate.isAfter(DateTime.now())) {
          started = candidate;
        }
      }
    }
    return (ip: ip, started: started);
  }

  Future<({String? ip, DateTime? started})> readTunnelDetails() async {
    if (!Platform.isWindows || !await isConnected()) {
      return (ip: null, started: null);
    }
    const script = r'''
$ErrorActionPreference = 'SilentlyContinue'
$address = Get-NetIPAddress -InterfaceAlias 'KlyxVPN' -AddressFamily IPv4 |
  Where-Object { $_.IPAddress -and $_.IPAddress -notlike '169.254.*' -and $_.IPAddress -ne '0.0.0.0' } |
  Select-Object -First 1 -ExpandProperty IPAddress
if ($address) { Write-Output "IP=$address" }
$service = Get-CimInstance Win32_Service |
  Where-Object { $_.Name -eq 'WireGuardTunnel$KlyxVPN' } |
  Select-Object -First 1
if ($service -and $service.ProcessId -gt 0) {
  $proc = Get-CimInstance Win32_Process -Filter "ProcessId=$($service.ProcessId)"
  if ($proc -and $proc.CreationDate) {
    Write-Output ("START=" + $proc.CreationDate.ToString('o'))
  }
}
''';
    try {
      final result = await Process.run('powershell.exe', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        script,
      ], runInShell: false).timeout(const Duration(seconds: 10));
      if (result.exitCode != 0) return (ip: null, started: null);
      return parseTunnelDetails(result.stdout.toString());
    } catch (_) {
      return (ip: null, started: null);
    }
  }

  /// Whether the KlyxVPN tunnel has completed a recent WireGuard handshake.
  ///
  /// A running Windows tunnel service alone does not prove that packets
  /// reached the VPN server. Keep this diagnostic read-only.
  HandshakeState lastHandshakeState = HandshakeState.unavailable;

  Future<bool> hasRecentHandshake() async {
    HandshakeState state = HandshakeState.unavailable;
    try {
      if (Platform.isWindows && await File(wgExe).exists()) {
        final result = await Process.run(wgExe, [
          'show',
          'KlyxVPN',
          'latest-handshakes',
        ], runInShell: false).timeout(const Duration(seconds: 8));
        if (result.exitCode == 0) {
          state = parseHandshakeState(result.stdout.toString());
        } else {
          VpnDiagnosticLog.local?.record(VpnEvent.handshakeQueryFailed);
        }
      }
    } catch (_) {
      VpnDiagnosticLog.local?.record(VpnEvent.handshakeQueryFailed);
    }
    if (lastHandshakeState != state) {
      VpnDiagnosticLog.local?.record(switch (state) {
        HandshakeState.healthy => VpnEvent.handshakeHealthy,
        HandshakeState.waiting => VpnEvent.handshakeWaiting,
        HandshakeState.stale => VpnEvent.handshakeStale,
        HandshakeState.unavailable => VpnEvent.handshakeUnavailable,
      });
    }
    lastHandshakeState = state;
    return state == HandshakeState.healthy;
  }

  static HandshakeState parseHandshakeState(
    String output, {
    DateTime? now,
    Duration maxAge = const Duration(minutes: 3),
  }) {
    final seconds = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    var sawZero = false;
    var sawStale = false;
    var malformed = false;
    for (final line in output.split(RegExp(r'[\r\n]+'))) {
      if (line.trim().isEmpty) continue;
      final fields = line.trim().split(RegExp(r'\s+'));
      if (fields.length != 2 ||
          !RegExp(r'^[A-Za-z0-9+/]{43}=$').hasMatch(fields[0])) {
        malformed = true;
        continue;
      }
      final timestamp = int.tryParse(fields[1]);
      if (timestamp == null || timestamp < 0 || timestamp > seconds) {
        malformed = true;
      } else if (timestamp == 0) {
        sawZero = true;
      } else if (seconds - timestamp <= maxAge.inSeconds) {
        return HandshakeState.healthy;
      } else {
        sawStale = true;
      }
    }
    if (malformed) return HandshakeState.unavailable;
    if (sawStale) return HandshakeState.stale;
    if (sawZero) return HandshakeState.waiting;
    return HandshakeState.unavailable;
  }

  static bool parseRecentHandshake(
    String output, {
    DateTime? now,
    Duration maxAge = const Duration(minutes: 3),
  }) =>
      parseHandshakeState(output, now: now, maxAge: maxAge) ==
      HandshakeState.healthy;

  /// Cumulative received and transmitted bytes reported by WireGuard.
  /// The CLI output contains one peer per line: public key, RX, TX.
  static ({int received, int sent})? parseTransfer(String output) {
    var rx = 0;
    var tx = 0;
    var found = false;
    for (final line in output.split(RegExp(r'[\r\n]+'))) {
      final fields = line.trim().split(RegExp(r'\s+'));
      if (fields.length != 3 ||
          !RegExp(r'^[A-Za-z0-9+/]{43}=$').hasMatch(fields[0])) {
        continue;
      }
      final received = int.tryParse(fields[1]);
      final sent = int.tryParse(fields[2]);
      if (received == null || sent == null || received < 0 || sent < 0) {
        continue;
      }
      rx += received;
      tx += sent;
      found = true;
    }
    return found ? (received: rx, sent: tx) : null;
  }

  Future<({int received, int sent})?> readTransfer() async {
    if (!Platform.isWindows || !await File(wgExe).exists()) return null;
    try {
      final result = await Process.run(wgExe, [
        'show',
        'KlyxVPN',
        'transfer',
      ], runInShell: false).timeout(const Duration(seconds: 8));
      if (result.exitCode != 0) {
        VpnDiagnosticLog.local?.record(VpnEvent.transferQueryFailed);
        return null;
      }
      return parseTransfer(result.stdout.toString());
    } catch (_) {
      VpnDiagnosticLog.local?.record(VpnEvent.transferQueryFailed);
      return null;
    }
  }

  static String makeConfig({
    required String privateKey,
    required String address,
    required String publicKey,
    required String endpoint,
    String dns = '1.1.1.1',
    String? multiHopAddress,
  }) {
    final keyPattern = RegExp(r'^[A-Za-z0-9+/]{43}=$');
    if (!keyPattern.hasMatch(privateKey) ||
        !keyPattern.hasMatch(publicKey) ||
        !(multiHopAddress == null
            ? RegExp(r'^10\.66\.0\.\d{1,3}/32$').hasMatch(address)
            : MultiHopProfile.validAddresses(address, multiHopAddress)) ||
        InternetAddress.tryParse(address.split('/').first)?.type !=
            InternetAddressType.IPv4 ||
        !RegExp(r'^[A-Za-z0-9.\-]+:[0-9]{2,5}$').hasMatch(endpoint) ||
        !RegExp(r'^\d{1,3}(?:\.\d{1,3}){3}$').hasMatch(dns) ||
        InternetAddress.tryParse(dns)?.type != InternetAddressType.IPv4) {
      throw ArgumentError('Недопустимі VPN-налаштування.');
    }
    final port = int.tryParse(endpoint.split(':').last);
    if (port == null || port < 1 || port > 65535) {
      throw ArgumentError('Недопустимий UDP-порт.');
    }
    return '[Interface]\n'
        'PrivateKey = $privateKey\n'
        'Address = $address${multiHopAddress == null ? '' : ', $multiHopAddress'}\n'
        '${multiHopAddress == null ? '' : 'MTU = 1280\n'}'
        'DNS = $dns\n\n'
        '[Peer]\n'
        'PublicKey = $publicKey\n'
        'AllowedIPs = 0.0.0.0/0${multiHopAddress == null ? '' : ', ::/0'}\n'
        'Endpoint = $endpoint\n'
        'PersistentKeepalive = 25\n';
  }

  Future<Directory> _restrictedDirectory() async {
    final root = Platform.environment['LOCALAPPDATA'];
    if (root == null || root.isEmpty) {
      throw StateError('Немає локального Windows-профілю.');
    }
    final dir = Directory('$root\\KlyxVPN\\Private');
    if (!await dir.exists()) await dir.create(recursive: true);
    // Never place private WireGuard keys under shared TEMP or Downloads.
    // Use SIDs instead of localized group names. This works on Ukrainian,
    // English and other Windows installations alike.
    final identity = await Process.run('whoami.exe', [
      '/user',
      '/fo',
      'csv',
      '/nh',
    ], runInShell: false).timeout(const Duration(seconds: 10));
    final currentSid = RegExp(r'S-1-(?:[0-9]+-)+[0-9]+')
        .firstMatch(identity.stdout.toString())
        ?.group(0);
    if (identity.exitCode != 0 || currentSid == null) {
      throw StateError('Неможливо перевірити Windows-профіль.');
    }
    final acl = await Process.run('icacls.exe', [
      dir.path,
      '/inheritance:r',
      '/grant:r',
      '*$currentSid:(OI)(CI)F',
      '*S-1-5-18:(OI)(CI)F',
      '*S-1-5-32-544:(OI)(CI)F',
    ], runInShell: false).timeout(const Duration(seconds: 10));
    if (acl.exitCode != 0) {
      throw StateError('Не вдалося захистити файл конфігурації VPN.');
    }
    return dir;
  }

  Future<void> connect({
    required String privateKey,
    required String address,
    required String publicKey,
    required String endpoint,
    required String dns,
  }) => _connect(
    privateKey: privateKey,
    address: address,
    publicKey: publicKey,
    endpoint: endpoint,
    dns: dns,
  );

  Future<void> connectMultiHop(String privateKey, MultiHopProfile profile) =>
      _connect(
        privateKey: privateKey,
        address: profile.addressV4,
        publicKey: profile.publicKey,
        endpoint: profile.endpoint,
        dns: profile.dns,
        multiHopAddress: profile.addressV6,
      );

  Future<void> _connect({
    required String privateKey,
    required String address,
    required String publicKey,
    required String endpoint,
    required String dns,
    String? multiHopAddress,
  }) async {
    await checkInstalled();
    await checkAdministrator();
    final state = await queryServiceState();
    if (state != null && state != 1) {
      throw StateError('VPN-служба вже запущена або змінює стан.');
    }
    if (state == 1) await disconnect();
    final config = makeConfig(
      privateKey: privateKey,
      address: address,
      publicKey: publicKey,
      endpoint: endpoint,
      dns: dns,
      multiHopAddress: multiHopAddress,
    );
    final dir = await _restrictedDirectory();
    final file = File('${dir.path}\\KlyxVPN.conf');
    try {
      await file.writeAsString(config, flush: true);
      // ACLs were applied to the containing folder before creating the file.
      final p = await Process.run(wireguardExe, [
        '/installtunnelservice',
        file.path,
      ], runInShell: false).timeout(const Duration(seconds: 30));
      // The installer command can return before Windows reports RUNNING.
      // A late service start is a success even if the command returned an
      // error: the actual service state is authoritative.
      final running = await waitForRunning(
        () async => await queryServiceState() == 4,
      );
      if (!running) {
        if (p.exitCode != 0) {
          throw StateError('WireGuard не зміг запустити VPN-службу.');
        }
        throw StateError(
          'VPN-служба не запустилась за 12 секунд. Перевір журнали WireGuard.',
        );
      }
      // The UI still waits for a real WireGuard handshake before calling
      // this connection protected.
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> disconnect() async {
    await checkInstalled();
    await checkAdministrator();
    final p = await Process.run(wireguardExe, [
      '/uninstalltunnelservice',
      'KlyxVPN',
    ], runInShell: false).timeout(const Duration(seconds: 25));
    final removed = await waitForRunning(
      () async => await queryServiceState() == null,
    );
    if (!removed) {
      throw StateError('Не вдалося вимкнути VPN-службу (код ${p.exitCode}).');
    }
  }

  Future<void> closeErasedAccount({String? accountId}) async {
    if (await isConnected()) await disconnect();
    if (accountId != null) {
      final name = accountKeyName(accountId);
      final scoped = await _storage.read(key: name);
      final legacy = await _storage.read(key: privateKeyName);
      if (scoped != null && scoped == legacy) {
        await _storage.delete(key: privateKeyName);
      }
      await _storage.delete(key: name);
    }
  }
}
