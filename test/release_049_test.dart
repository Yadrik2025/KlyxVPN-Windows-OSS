import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/reconnect_policy.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';

void main() {
  test('Retry budget is bounded and resets after a verified connection', () {
    final policy = ReconnectPolicy();
    final t = DateTime.utc(2026, 11, 30);
    expect(policy.reserve(t), isTrue);
    expect(policy.reserve(t.add(const Duration(seconds: 19))), isFalse);
    expect(policy.reserve(t.add(const Duration(seconds: 20))), isTrue);
    expect(policy.reserve(t.add(const Duration(seconds: 59))), isFalse);
    expect(policy.reserve(t.add(const Duration(seconds: 60))), isTrue);
    expect(policy.reserve(t.add(const Duration(days: 1))), isFalse);
    policy.reset();
    expect(policy.reserve(t), isTrue);
  });

  test('SCM state distinguishes stopped, pending, running and unknown', () {
    expect(WindowsWireGuard.parseServiceState('STATE : 1 STOPPED'), 1);
    expect(WindowsWireGuard.parseServiceState('STATE : 2 START_PENDING'), 2);
    expect(WindowsWireGuard.parseServiceState('STATE : 3 STOP_PENDING'), 3);
    expect(WindowsWireGuard.parseServiceState('СТАН : 4 RUNNING'), 4);
    expect(WindowsWireGuard.parseServiceState('STATUS : 4 RUNNING'), 4);
    expect(WindowsWireGuard.parseServiceState('TOESTAND : 4 RUNNING'), 4);
    expect(WindowsWireGuard.parseServiceState('WIN32_EXIT_CODE : 4'), isNull);
    expect(WindowsWireGuard.parseServiceState('STATE : 9'), isNull);
  });

  test('WireGuard config rejects out-of-range IPv4 addresses', () {
    String config(String address, String dns) => WindowsWireGuard.makeConfig(
      privateKey: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      publicKey: 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
      address: address,
      endpoint: '192.0.2.1:51820',
      dns: dns,
    );
    expect(() => config('10.66.0.999/32', '1.1.1.1'), throwsArgumentError);
    expect(() => config('10.66.0.42/32', '999.1.1.1'), throwsArgumentError);
    expect(
      config('10.66.0.42/32', '1.1.1.1'),
      contains('AllowedIPs = 0.0.0.0/0'),
    );
  });
}
