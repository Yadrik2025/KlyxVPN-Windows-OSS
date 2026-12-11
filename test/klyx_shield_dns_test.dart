import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/klyx_shield_dns.dart';

void main() {
  test(
    'Only an opt-in Poland node with healthy server metadata uses Shield DNS',
    () {
      expect(KlyxShieldDns.rolloutEnabled, isTrue);
      const oldDns = '1.1.1.1';
      final node = {
        'id': 'node-1',
        'shield_allowed': true,
        'shield_ready': true,
        'shield_dns': '10.66.0.1',
      };
      expect(
        KlyxShieldDns.select(defaultDns: oldDns, requested: true, node: node),
        '10.66.0.1',
      );
      expect(
        KlyxShieldDns.select(defaultDns: oldDns, requested: false, node: node),
        oldDns,
      );
      expect(
        KlyxShieldDns.select(
          defaultDns: oldDns,
          requested: true,
          node: {...node, 'shield_ready': false},
        ),
        oldDns,
      );
      expect(
        KlyxShieldDns.select(
          defaultDns: oldDns,
          requested: true,
          node: {...node, 'id': 'node-nl-1', 'shield_ready': false},
        ),
        oldDns,
      );
      expect(
        KlyxShieldDns.select(
          defaultDns: oldDns,
          requested: true,
          node: {...node, 'id': 'node-nl-1'},
        ),
        '10.66.0.1',
      );
      expect(
        KlyxShieldDns.select(
          defaultDns: oldDns,
          requested: true,
          node: {...node, 'id': 'node-0123456789abcdef'},
        ),
        '10.66.0.1',
      );
      expect(
        KlyxShieldDns.select(
          defaultDns: oldDns,
          requested: true,
          node: {...node, 'id': 'node-not-real'},
        ),
        oldDns,
      );
    },
  );

  test('Malformed, public, off-node and hostile DNS values fail closed', () {
    final candidates = <dynamic>[
      null,
      '8.8.8.8',
      '127.0.0.1',
      '169.254.0.1',
      '10.66.0.2',
      '10.67.0.1',
      '10.66.1.1',
      '10.66.0.0',
      '10.66.0.255',
      '10.66.0.1; reboot',
      '10.66.0.1\\nDNS = 9.9.9.9',
      'example.com',
      ['10.66.0.1'],
      0,
    ];
    for (final candidate in candidates) {
      expect(
        KlyxShieldDns.select(
          defaultDns: '9.9.9.9',
          requested: true,
          node: {
            'id': 'node-1',
            'shield_allowed': true,
            'shield_ready': true,
            'shield_dns': candidate,
          },
        ),
        '9.9.9.9',
      );
    }
  });

  test('Missing API readiness never replaces an existing resolver', () {
    expect(
      KlyxShieldDns.select(
        defaultDns: '1.0.0.1',
        requested: true,
        node: {'id': 'node-1'},
      ),
      '1.0.0.1',
    );
  });
}
