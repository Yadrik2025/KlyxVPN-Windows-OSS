import 'dart:io';

enum HandshakeState { unavailable, waiting, stale, healthy }

enum TunnelHealth { stopped, checking, unavailable, stalled, healthy }

/// Running is not equivalent to protected; unavailable is not a failed handshake.
class TunnelWatchdog {
  DateTime? _unhealthySince;
  TunnelHealth observe(bool running, HandshakeState handshake, DateTime now) {
    if (!running ||
        handshake == HandshakeState.healthy ||
        handshake == HandshakeState.unavailable) {
      _unhealthySince = null;
      return !running
          ? TunnelHealth.stopped
          : handshake == HandshakeState.healthy
          ? TunnelHealth.healthy
          : TunnelHealth.unavailable;
    }
    if (_unhealthySince == null || now.isBefore(_unhealthySince!)) {
      _unhealthySince = now;
    }
    return now.difference(_unhealthySince!) >= const Duration(seconds: 45)
        ? TunnelHealth.stalled
        : TunnelHealth.checking;
  }

  void reset() => _unhealthySince = null;
}

enum VpnEvent {
  serviceQueryFailed,
  handshakeQueryFailed,
  transferQueryFailed,
  handshakeHealthy,
  handshakeWaiting,
  handshakeStale,
  handshakeUnavailable,
  tunnelStopped,
  tunnelChecking,
  tunnelUnavailable,
  tunnelStalled,
  tunnelHealthy,
  connectRequested,
  disconnectRequested,
  reconnectRequested,
  reconnectBudgetExhausted,
  operationFailed,
  operationSucceeded,
}

/// Local diagnostics: fixed event identifiers only, no keys, IPs, tokens,
/// raw command output, traffic payloads or browsing history.
class VpnDiagnosticLog {
  VpnDiagnosticLog(this.directory, {this.maxBytes = 131072});
  final Directory directory;
  final int maxBytes;
  final Map<VpnEvent, DateTime> _last = {};
  static VpnDiagnosticLog? _local;

  static VpnDiagnosticLog? get local {
    if (!Platform.isWindows) return null;
    final root = Platform.environment['LOCALAPPDATA'];
    if (root == null || root.isEmpty) return null;
    return _local ??= VpnDiagnosticLog(
      Directory('$root\\KlyxVPN\\Diagnostics'),
    );
  }

  File get file =>
      File('${directory.path}${Platform.pathSeparator}KlyxVPN.log');

  void record(VpnEvent event, {DateTime? now}) {
    final time = (now ?? DateTime.now()).toUtc();
    final last = _last[event];
    if (last != null &&
        !time.isBefore(last) &&
        time.difference(last) < const Duration(seconds: 30)) {
      return;
    }
    try {
      directory.createSync(recursive: true);
      final line = '${time.toIso8601String()} 0.5.18 ${event.name}\n';
      final current = file;
      if (current.existsSync() &&
          current.lengthSync() + line.length > maxBytes) {
        final previous = File('${current.path}.1');
        if (previous.existsSync()) previous.deleteSync();
        current.renameSync(previous.path);
      }
      current.writeAsStringSync(line, mode: FileMode.append, flush: true);
      _last[event] = time;
    } catch (_) {
      // Diagnostics must not interrupt a VPN session.
    }
  }
}
