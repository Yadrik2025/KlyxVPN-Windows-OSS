import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/shield_ipv6_audit.dart';

void main() {
  test('disconnected tunnel never pretends leak check passed', () {
    expect(
      ShieldIpv6Audit.classify(tunnelConnected: false, ipv6Routes: []),
      'not-connected',
    );
  });
  test('an IPv6 default route on Wi-Fi is an explicit bypass risk', () {
    expect(
      ShieldIpv6Audit.classify(
        tunnelConnected: true,
        ipv6Routes: [
          {'DestinationPrefix': '::/0', 'InterfaceAlias': 'Wi-Fi'},
        ],
      ),
      'potential-ipv6-bypass',
    );
  });
  test('WireGuard-only IPv6 default route is not the external bypass case', () {
    expect(
      ShieldIpv6Audit.classify(
        tunnelConnected: true,
        ipv6Routes: [
          {'DestinationPrefix': '::/0', 'InterfaceAlias': 'KlyxVPN'},
        ],
      ),
      'no-external-ipv6-default-route',
    );
  });
  test('link-local Wi-Fi IPv6 route does not imply external default route', () {
    expect(
      ShieldIpv6Audit.classify(
        tunnelConnected: true,
        ipv6Routes: [
          {'DestinationPrefix': 'fe80::/64', 'InterfaceAlias': 'Wi-Fi'},
        ],
      ),
      'no-external-ipv6-default-route',
    );
  });
  test('malformed route metadata must fail to unknown', () {
    expect(ShieldIpv6Audit.parseRoutes([5]), isNull);
    expect(
      ShieldIpv6Audit.classify(
        tunnelConnected: true,
        ipv6Routes: [
          {'DestinationPrefix': '::/0', 'InterfaceAlias': null},
        ],
      ),
      'unknown',
    );
    expect(
      ShieldIpv6Audit.classify(tunnelConnected: true, ipv6Routes: null),
      'unknown',
    );
  });
  test('single JSON object and list both parse', () {
    final one = ShieldIpv6Audit.parseRoutes({
      'DestinationPrefix': '::/0',
      'InterfaceAlias': 'Wi-Fi',
    });
    final many = ShieldIpv6Audit.parseRoutes([
      {'DestinationPrefix': '::/0', 'InterfaceAlias': 'KlyxVPN'},
      {'DestinationPrefix': '::/0', 'InterfaceAlias': 'Wi-Fi'},
    ]);
    expect(one, hasLength(1));
    expect(many, hasLength(2));
    expect(
      ShieldIpv6Audit.classify(tunnelConnected: true, ipv6Routes: many),
      'potential-ipv6-bypass',
    );
  });
}
