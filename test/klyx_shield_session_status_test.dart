import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/klyx_shield_dns.dart';

void main() {
  test(
    'Shield status needs tunnel, fresh handshake and app-configured DNS',
    () {
      expect(
        KlyxShieldDns.sessionConfigured(
          tunnelRunning: false,
          handshakeVerified: true,
          sessionDns: '10.66.0.1',
        ),
        isFalse,
      );
      expect(
        KlyxShieldDns.sessionConfigured(
          tunnelRunning: true,
          handshakeVerified: false,
          sessionDns: '10.66.0.1',
        ),
        isFalse,
      );
      expect(
        KlyxShieldDns.sessionConfigured(
          tunnelRunning: true,
          handshakeVerified: true,
          sessionDns: null,
        ),
        isFalse,
      );
      expect(
        KlyxShieldDns.sessionConfigured(
          tunnelRunning: true,
          handshakeVerified: true,
          sessionDns: '9.9.9.9',
        ),
        isFalse,
      );
      expect(
        KlyxShieldDns.sessionConfigured(
          tunnelRunning: true,
          handshakeVerified: true,
          sessionDns: '10.66.0.1',
        ),
        isTrue,
      );
    },
  );
}
