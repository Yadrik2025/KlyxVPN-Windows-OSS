/// Read-only, fail-safe classification of Windows IPv6 routes for Shield QA.
/// This is a network risk indicator, not proof of DNS leak prevention.
class ShieldIpv6Audit {
  static const String tunnelAlias = 'KlyxVPN';

  /// Parses Windows PowerShell ConvertTo-Json results (one object or list).
  /// An unparseable result must be considered unknown, not safe.
  static List<Map<String, dynamic>>? parseRoutes(Object? value) {
    if (value == null) return <Map<String, dynamic>>[];
    final records = value is List ? value : <Object>[value];
    final result = <Map<String, dynamic>>[];
    for (final item in records) {
      if (item is! Map) return null;
      final route = <String, dynamic>{};
      for (final entry in item.entries) {
        if (entry.key is! String) return null;
        route[entry.key as String] = entry.value;
      }
      result.add(route);
    }
    return result;
  }

  /// Returns one of: not-connected, unknown, potential-ipv6-bypass,
  /// no-external-ipv6-default-route.
  static String classify({
    required bool tunnelConnected,
    required List<Map<String, dynamic>>? ipv6Routes,
  }) {
    if (!tunnelConnected) return 'not-connected';
    if (ipv6Routes == null) return 'unknown';
    for (final route in ipv6Routes) {
      final prefix = route['DestinationPrefix'];
      final alias = route['InterfaceAlias'];
      if (prefix is! String || alias is! String) return 'unknown';
      if (prefix != '::/0') continue;
      if (alias != tunnelAlias && !alias.startsWith('Loopback')) {
        return 'potential-ipv6-bypass';
      }
    }
    return 'no-external-ipv6-default-route';
  }
}
