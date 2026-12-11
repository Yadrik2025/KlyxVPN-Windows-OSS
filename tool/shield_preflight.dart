import 'dart:convert';
import 'dart:io';

import 'package:klyxvpn_windows/vpn/shield_dns_probe_policy.dart';
import 'package:klyxvpn_windows/vpn/shield_ipv6_audit.dart';

/// Klyx Shield 0.4 QA preflight: read-only, no VPN service or network changes.
/// Run: dart run tool/shield_preflight.dart
/// Never tests DNS unless Windows selects the KlyxVPN route to 10.66.0.1.
Future<void> main() async {
  if (!Platform.isWindows) {
    stderr.writeln('Windows only.');
    exitCode = 2;
    return;
  }

  Future<ProcessResult?> query(String command) async {
    try {
      return await Process.run('powershell.exe', [
        '-NoLogo',
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        command,
      ], runInShell: false).timeout(const Duration(seconds: 12));
    } catch (_) {
      return null;
    }
  }

  final service = await query(
    r"(Get-Service -Name 'WireGuardTunnel$KlyxVPN' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Status) -as [string]",
  );
  // RUNNING does not prove a healthy WireGuard peer handshake.
  final running =
      service?.exitCode == 0 &&
      service?.stdout.toString().trim().toLowerCase() == 'running';

  final v6Response = await query(
    r"ConvertTo-Json -InputObject @((Get-NetRoute -AddressFamily IPv6 -ErrorAction Stop | Where-Object { $_.DestinationPrefix -eq '::/0' -and $_.State -eq 'Alive' } | Select-Object DestinationPrefix, InterfaceAlias)) -Compress",
  );
  List<Map<String, dynamic>>? v6;
  if (v6Response?.exitCode == 0) {
    try {
      v6 = ShieldIpv6Audit.parseRoutes(
        jsonDecode(v6Response!.stdout.toString()),
      );
    } catch (_) {
      v6 = null;
    }
  }
  final ipv6Risk = ShieldIpv6Audit.classify(
    tunnelConnected: running,
    ipv6Routes: v6,
  );

  // Route lookup must return the tunnel alias before any DNS request is sent.
  // No fallback probing via Wi-Fi, localhost, public resolvers or another node.
  String? routeAlias;
  if (running) {
    final route = await query(
      r"Find-NetRoute -RemoteIPAddress 10.66.0.1 -ErrorAction Stop | Select-Object -First 1 -ExpandProperty InterfaceAlias",
    );
    if (route?.exitCode == 0) {
      final value = route!.stdout.toString().trim();
      if (value.isNotEmpty && !value.contains('\n')) routeAlias = value;
    }
  }
  // A running service and VPN route alone can exist before the encrypted
  // handshake succeeds. Read only the handshake timestamps; never include
  // peer identities, private keys or raw command output in the report.
  var handshakeVerified = false;
  if (running && routeAlias == ShieldDnsProbePolicy.tunnelAlias) {
    final programFiles = Platform.environment['ProgramFiles'];
    if (programFiles != null && programFiles.isNotEmpty) {
      final wgPath = '$programFiles\\WireGuard\\wg.exe';
      if (await File(wgPath).exists()) {
        try {
          final result = await Process.run(wgPath, [
            'show',
            'KlyxVPN',
            'latest-handshakes',
          ], runInShell: false).timeout(const Duration(seconds: 8));
          if (result.exitCode == 0) {
            handshakeVerified = ShieldDnsProbePolicy.hasRecentHandshake(
              result.stdout.toString(),
            );
          }
        } catch (_) {
          handshakeVerified = false;
        }
      }
    }
  }
  final allowed = ShieldDnsProbePolicy.canProbe(
    wireguardServiceRunning: running,
    handshakeVerified: handshakeVerified,
    selectedRouteAlias: routeAlias,
  );

  Future<List<String>?> dnsQuery(String name) async {
    if (!allowed) return null;
    // Fixed domain names and the private tunnel resolver. Never query the
    // user's browsing history; results contain only these two test domains.
    final response = await query(
      "ConvertTo-Json -InputObject @((Resolve-DnsName -Server 10.66.0.1 -Name $name -Type A -DnsOnly -NoHostsFile -ErrorAction Stop | Where-Object { \$_.Type -eq 'A' } | Select-Object -ExpandProperty IPAddress)) -Compress",
    );
    if (response?.exitCode != 0) return null;
    try {
      final value = jsonDecode(response!.stdout.toString());
      if (value is List) return value.whereType<String>().toList();
      if (value is String) return [value];
      return null;
    } catch (_) {
      return null;
    }
  }

  final normal = await dnsQuery('example.com');
  final blocked = await dnsQuery('doubleclick.net');
  final filterResult = ShieldDnsProbePolicy.classify(
    canProbe: allowed,
    normalAddresses: normal,
    adAddresses: blocked,
  );
  stdout.writeln(
    const JsonEncoder.withIndent('  ').convert({
      'schema': 1,
      'feature': 'Klyx Shield 0.4.0 read-only preflight',
      'wireguard_service_running': running,
      'ipv6_route_risk': ipv6Risk,
      'tunnel_dns_route_verified': allowed,
      'fixed_dns_resolver': ShieldDnsProbePolicy.resolver,
      'dns_filter_probe': filterResult,
      'wireguard_handshake_verified': handshakeVerified,
      'dns_leak_test': 'not-run',
      'private_dns_doh_test': 'not-run',
      'safe_to_claim_dns_leak_protection': false,
      'changes_made': false,
    }),
  );

  exitCode = ipv6Risk == 'potential-ipv6-bypass'
      ? 2
      : !running
      ? 3
      : ipv6Risk == 'unknown'
      ? 4
      : !allowed
      ? 5
      : filterResult != 'filter-answered-over-verified-route'
      ? 6
      : 0;
}
