/// Safety guard for explicit DNS queries to Poland's tunnel-only resolver.
/// A 'running' service by itself is not sufficient: route selection must
/// first be verified as belonging to the KlyxVPN tunnel.
class ShieldDnsProbePolicy {
  static const resolver = '10.66.0.1';
  static const tunnelAlias = 'KlyxVPN';

  /// Pure Dart timestamp validation so the read-only CLI does not depend on
  /// Flutter's engine. Reject malformed rows and future/stale handshakes.
  static bool hasRecentHandshake(String output, {DateTime? now}) {
    final seconds = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    var recent = false;
    var sawRow = false;
    for (final line in output.split(RegExp(r'[\r\n]+'))) {
      if (line.trim().isEmpty) continue;
      sawRow = true;
      final fields = line.trim().split(RegExp(r'\s+'));
      if (fields.length != 2 ||
          !RegExp(r'^[A-Za-z0-9+/]{43}=$').hasMatch(fields[0])) {
        return false;
      }
      final stamp = int.tryParse(fields[1]);
      if (stamp == null || stamp < 0 || stamp > seconds) return false;
      if (stamp > 0 && seconds - stamp <= 180) recent = true;
    }
    return sawRow && recent;
  }

  static bool canProbe({
    required bool wireguardServiceRunning,
    required bool handshakeVerified,
    required String? selectedRouteAlias,
  }) =>
      wireguardServiceRunning &&
      handshakeVerified &&
      selectedRouteAlias != null &&
      selectedRouteAlias.trim().toLowerCase() == tunnelAlias.toLowerCase();

  /// Probes verify one fixed DNS resolver, not a general DNS leak guarantee.
  static String classify({
    required bool canProbe,
    required List<String>? normalAddresses,
    required List<String>? adAddresses,
  }) {
    if (!canProbe) return 'not-run-route-not-verified';
    if (normalAddresses == null ||
        normalAddresses.isEmpty ||
        !normalAddresses.any(_isOrdinaryIpv4)) {
      return 'normal-lookup-failed';
    }
    if (adAddresses == null ||
        adAddresses.isEmpty ||
        !adAddresses.every((address) => address == '0.0.0.0')) {
      return 'ad-block-not-confirmed';
    }
    return 'filter-answered-over-verified-route';
  }

  static bool _isOrdinaryIpv4(String address) {
    final parts = address.split('.');
    if (parts.length != 4) return false;
    final octets = parts.map(int.tryParse).toList();
    if (octets.any((value) => value == null || value < 0 || value > 255)) {
      return false;
    }
    return address != '0.0.0.0' && address != '127.0.0.1';
  }
}
