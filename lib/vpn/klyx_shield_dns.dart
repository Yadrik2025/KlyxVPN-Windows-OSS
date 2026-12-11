import 'dart:io';

/// Fail-closed DNS selection for future managed Klyx Shield nodes.
/// A saved preference alone is NEVER proof that a filtered resolver is online.
class KlyxShieldDns {
  // QA opt-in only; never override DNS without a fresh server readiness flag.
  static const bool rolloutEnabled = true;

  /// True only for the current app-configured tunnel with a verified
  /// handshake. This is NOT a guarantee of leak-free DNS traffic.
  static bool sessionConfigured({
    required bool tunnelRunning,
    required bool handshakeVerified,
    required String? sessionDns,
  }) => tunnelRunning && handshakeVerified && sessionDns == '10.66.0.1';

  static String select({
    required String defaultDns,
    required bool requested,
    required Map<String, dynamic> node,
  }) {
    if (!rolloutEnabled ||
        !requested ||
        node['shield_allowed'] != true ||
        node['shield_ready'] != true ||
        !_supportsVerifiedNode(node['id'])) {
      return defaultDns;
    }
    final candidate = node['shield_dns'];
    if (candidate != '10.66.0.1' || !_isTunnelIpv4(candidate as String)) {
      return defaultDns;
    }
    return candidate;
  }

  /// Only an explicitly advertised private tunnel address is permitted.
  /// Reject public resolvers, loopback, multicast, injection and hostnames.
  // A server may select Shield only with authenticated, fresh API readiness.
  // NL and managed nodes remain disabled until their own readiness is true.
  static bool _supportsVerifiedNode(Object? id) =>
      id == 'node-1' ||
      id == 'node-nl-1' ||
      (id is String && RegExp(r'^node-[0-9a-f]{16}$').hasMatch(id));

  static bool _isTunnelIpv4(String address) {
    final parsed = InternetAddress.tryParse(address);
    if (parsed == null || parsed.type != InternetAddressType.IPv4) return false;
    final parts = address.split('.');
    if (parts.length != 4 || parts.any((p) => p.isEmpty || p.length > 3)) {
      return false;
    }
    // Klyx's legacy tunnel address range; expand only with provisioned nodes.
    return parts[0] == '10' &&
        parts[1] == '66' &&
        parts[2] == '0' &&
        int.tryParse(parts[3]) != null &&
        int.parse(parts[3]) >= 1 &&
        int.parse(parts[3]) <= 254;
  }
}
