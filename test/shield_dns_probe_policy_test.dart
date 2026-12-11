import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/shield_dns_probe_policy.dart';

void main() {
  test('no DNS probe unless both service and recent handshake are healthy', () {
    expect(
      ShieldDnsProbePolicy.canProbe(
        wireguardServiceRunning: false,
        handshakeVerified: true,
        selectedRouteAlias: 'KlyxVPN',
      ),
      isFalse,
    );
    expect(
      ShieldDnsProbePolicy.canProbe(
        wireguardServiceRunning: true,
        handshakeVerified: false,
        selectedRouteAlias: 'KlyxVPN',
      ),
      isFalse,
    );
    expect(
      ShieldDnsProbePolicy.canProbe(
        wireguardServiceRunning: true,
        handshakeVerified: true,
        selectedRouteAlias: null,
      ),
      isFalse,
    );
    expect(
      ShieldDnsProbePolicy.canProbe(
        wireguardServiceRunning: true,
        handshakeVerified: true,
        selectedRouteAlias: 'Wi-Fi',
      ),
      isFalse,
    );
    expect(
      ShieldDnsProbePolicy.canProbe(
        wireguardServiceRunning: true,
        handshakeVerified: true,
        selectedRouteAlias: 'KlyxVPN',
      ),
      isTrue,
    );
  });
  test('DNS is never marked as tested when route is unverified', () {
    expect(
      ShieldDnsProbePolicy.classify(
        canProbe: false,
        normalAddresses: ['93.184.215.14'],
        adAddresses: ['0.0.0.0'],
      ),
      'not-run-route-not-verified',
    );
  });
  test('normal domain must actually resolve', () {
    expect(
      ShieldDnsProbePolicy.classify(
        canProbe: true,
        normalAddresses: null,
        adAddresses: ['0.0.0.0'],
      ),
      'normal-lookup-failed',
    );
    expect(
      ShieldDnsProbePolicy.classify(
        canProbe: true,
        normalAddresses: ['0.0.0.0'],
        adAddresses: ['0.0.0.0'],
      ),
      'normal-lookup-failed',
    );
  });
  test('advertising domain must be blocked', () {
    expect(
      ShieldDnsProbePolicy.classify(
        canProbe: true,
        normalAddresses: ['93.184.215.14'],
        adAddresses: ['142.250.1.2'],
      ),
      'ad-block-not-confirmed',
    );
    expect(
      ShieldDnsProbePolicy.classify(
        canProbe: true,
        normalAddresses: ['93.184.215.14'],
        adAddresses: null,
      ),
      'ad-block-not-confirmed',
    );
  });
  test('only fixed poland resolver over verified route is marked checked', () {
    expect(ShieldDnsProbePolicy.resolver, '10.66.0.1');
    expect(
      ShieldDnsProbePolicy.classify(
        canProbe: true,
        normalAddresses: ['104.20.23.154'],
        adAddresses: ['0.0.0.0'],
      ),
      'filter-answered-over-verified-route',
    );
  });

  test('WireGuard handshake must be recent, valid and not in the future', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true);
    const key = 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=';
    expect(
      ShieldDnsProbePolicy.hasRecentHandshake('$key\t1699999980', now: now),
      isTrue,
    );
    expect(
      ShieldDnsProbePolicy.hasRecentHandshake('$key\t1699999500', now: now),
      isFalse,
    );
    expect(
      ShieldDnsProbePolicy.hasRecentHandshake('$key\t1700000005', now: now),
      isFalse,
    );
    expect(
      ShieldDnsProbePolicy.hasRecentHandshake('$key\t0', now: now),
      isFalse,
    );
    expect(
      ShieldDnsProbePolicy.hasRecentHandshake('malformed', now: now),
      isFalse,
    );
    expect(ShieldDnsProbePolicy.hasRecentHandshake('', now: now), isFalse);
    expect(
      ShieldDnsProbePolicy.hasRecentHandshake(
        '$key\t1699999980\ninvalid',
        now: now,
      ),
      isFalse,
    );
  });
}
