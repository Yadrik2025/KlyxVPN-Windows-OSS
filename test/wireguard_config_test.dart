import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';

void main() {
  const privateKey = 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
  const publicKey = 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=';

  test('strict WireGuard config targets requested UDP port', () {
    final config = WindowsWireGuard.makeConfig(
      privateKey: privateKey,
      address: '10.66.0.42/32',
      publicKey: publicKey,
      endpoint: '141.11.197.188:33434',
      dns: '1.1.1.1',
    );
    expect(config, contains('Endpoint = 141.11.197.188:33434'));
    expect(config, contains('AllowedIPs = 0.0.0.0/0'));
    expect(config, contains('PrivateKey = $privateKey'));
  });

  test('refuses invalid endpoint and command injection', () {
    expect(
      () => WindowsWireGuard.makeConfig(
        privateKey: privateKey,
        address: '10.66.0.42/32',
        publicKey: publicKey,
        endpoint: '188.255.163.154:33434 & del C:/',
        dns: '1.1.1.1',
      ),
      throwsArgumentError,
    );
  });

  test('reads WireGuard traffic for one or more peers', () {
    const p1 = 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=';
    const p2 = 'CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC=';
    final one = WindowsWireGuard.parseTransfer('$p1\t1024\t2048');
    expect(one?.received, 1024);
    expect(one?.sent, 2048);
    final multiple = WindowsWireGuard.parseTransfer(
      '$p1\t100\t200\n$p2\t300\t400',
    );
    expect(multiple?.received, 400);
    expect(multiple?.sent, 600);
    expect(WindowsWireGuard.parseTransfer('invalid'), isNull);
    expect(WindowsWireGuard.parseTransfer('$p1\t-1\t22'), isNull);
  });

  test('validates recent WireGuard handshake, not just a running service', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true);
    bool verified(String output) =>
        WindowsWireGuard.parseRecentHandshake(output, now: now);
    const peer = 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=';
    expect(verified('$peer\t1699999940'), isTrue);
    expect(verified('$peer\t1699999700'), isFalse);
    expect(verified('$peer\t0'), isFalse);
    expect(verified('$peer\t1700000005'), isFalse);
    expect(verified('malformed'), isFalse);
    expect(verified('$peer\t0\n$peer\t1699999940'), isTrue);
  });
}
