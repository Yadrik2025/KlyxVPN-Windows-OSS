import 'package:flutter_test/flutter_test.dart';

import '../lib/shield_status.dart';

void main() {
  test('preference and VPN configuration are never verified protection', () {
    expect(
      shieldStatus(requested: true, access: true),
      ShieldStatus.unverified,
    );
    expect(
      shieldStatus(requested: true, access: true, probeOk: true).verified,
      false,
    );
    expect(
      shieldStatus(requested: true, access: true, vpnConfigured: true).verified,
      false,
    );
    expect(
      shieldStatus(requested: true, access: true, localActive: true).verified,
      true,
    );
  });
  test('access and transition override stale native state', () {
    expect(
      shieldStatus(requested: true, access: false, localActive: true),
      ShieldStatus.denied,
    );
    expect(
      shieldStatus(requested: true, access: null, localActive: true),
      ShieldStatus.checking,
    );
    expect(
      shieldStatus(
        requested: true,
        access: true,
        busy: true,
        localActive: true,
      ),
      ShieldStatus.starting,
    );
    expect(shieldStatus(requested: false, access: true), ShieldStatus.off);
    expect(
      shieldStatus(requested: true, access: true, failed: true),
      ShieldStatus.failed,
    );
    expect(
      shieldStatus(requested: false, access: true, vpnConfigured: true),
      ShieldStatus.reconnect,
    );
  });
  test('all status labels translated and fallback English', () {
    for (final value in ShieldStatus.values) {
      expect(value.label('uk'), isNot(value.label('en')));
      expect(value.label('ru'), isNot(value.label('en')));
      expect(value.label('pl'), value.label('en'));
      expect(value.label('uk'), isNot(contains('????')));
    }
  });
}
