import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';
import 'package:klyxvpn_windows/vpn/tunnel_diagnostics.dart';

void main() {
  test(
    'Handshake diagnostics distinguish no handshake, stale and query failure',
    () {
      final t = DateTime.utc(2026, 12, 1);
      final seconds = t.millisecondsSinceEpoch ~/ 1000;
      const peer = 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=';
      HandshakeState read(String value) =>
          WindowsWireGuard.parseHandshakeState(value, now: t);
      expect(read('$peer\t0'), HandshakeState.waiting);
      expect(read('$peer\t${seconds - 181}'), HandshakeState.stale);
      expect(read('$peer\t${seconds - 180}'), HandshakeState.healthy);
      expect(read('$peer\t${seconds + 1}'), HandshakeState.unavailable);
      expect(read('permission denied'), HandshakeState.unavailable);
      expect(read(''), HandshakeState.unavailable);
      expect(read('invalid\t0'), HandshakeState.unavailable);
    },
  );

  test('Watchdog requires sustained known handshake failure and resets on recovery', () {
    final w = TunnelWatchdog();
    final t = DateTime.utc(2026, 12, 1);
    expect(w.observe(true, HandshakeState.stale, t), TunnelHealth.checking);
    expect(
      w.observe(true, HandshakeState.stale, t.add(const Duration(seconds: 44))),
      TunnelHealth.checking,
    );
    expect(
      w.observe(true, HandshakeState.stale, t.add(const Duration(seconds: 45))),
      TunnelHealth.stalled,
    );
    expect(
      w.observe(
        true,
        HandshakeState.unavailable,
        t.add(const Duration(seconds: 46)),
      ),
      TunnelHealth.unavailable,
    );
    expect(
      w.observe(true, HandshakeState.stale, t.add(const Duration(seconds: 80))),
      TunnelHealth.checking,
    );
    expect(
      w.observe(
        true,
        HandshakeState.healthy,
        t.add(const Duration(seconds: 81)),
      ),
      TunnelHealth.healthy,
    );
    expect(
      w.observe(
        false,
        HandshakeState.stale,
        t.add(const Duration(seconds: 90)),
      ),
      TunnelHealth.stopped,
    );
  });

  test('Local event log is bounded and throttles repeated diagnostics', () {
    final dir = Directory.systemTemp.createTempSync('klyx-diag-test-');
    try {
      final log = VpnDiagnosticLog(dir, maxBytes: 120);
      final t = DateTime.utc(2026, 12, 1);
      log.record(VpnEvent.handshakeQueryFailed, now: t);
      log.record(
        VpnEvent.handshakeQueryFailed,
        now: t.add(const Duration(seconds: 1)),
      );
      expect(log.file.readAsLinesSync(), hasLength(1));
      log.record(VpnEvent.tunnelStalled, now: t);
      log.record(VpnEvent.tunnelHealthy, now: t);
      expect(log.file.lengthSync(), lessThanOrEqualTo(120));
      expect(File('${log.file.path}.1').existsSync(), isTrue);
      expect(log.file.readAsStringSync(), contains('tunnelHealthy'));
    } finally {
      dir.deleteSync(recursive: true);
    }
  });
}
