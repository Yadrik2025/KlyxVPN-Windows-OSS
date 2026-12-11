import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';
import 'package:klyxvpn_windows/vpn/klyx_shield_dns.dart';

void main() {
  test('Verified Poland Shield resolver is used in WireGuard config only on opt-in', () {
    const oldDns = '1.1.1.1';
    final selected = KlyxShieldDns.select(
      defaultDns: oldDns,
      requested: true,
      node: {
        'id': 'node-1',
        'dns': oldDns,
        'shield_allowed': true,
        'shield_ready': true,
        'shield_dns': '10.66.0.1',
      },
    );
    final config = WindowsWireGuard.makeConfig(
      privateKey: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      address: '10.66.0.42/32',
      publicKey: 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
      endpoint: '141.11.197.188:33434',
      dns: selected,
    );
    expect(config, contains('DNS = 10.66.0.1'));
    expect(config, isNot(contains('DNS = 1.1.1.1')));
    expect(config, contains('AllowedIPs = 0.0.0.0/0'));
  });
}
