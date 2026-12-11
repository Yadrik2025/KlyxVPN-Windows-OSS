import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';

void main() {
  test('Shield QA must not claim IPv6 protection on IPv4-only tunnel', () {
    final config = WindowsWireGuard.makeConfig(
      privateKey: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      address: '10.66.0.42/32',
      publicKey: 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
      endpoint: '188.255.163.154:33434',
      dns: '10.66.0.1',
    );
    expect(config, contains('DNS = 10.66.0.1'));
    expect(config, contains('AllowedIPs = 0.0.0.0/0'));
    expect(config, isNot(contains('::/0')));
    expect(config, isNot(contains('Address = fd')));
  });
}
