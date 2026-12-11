import 'dart:async';
import 'dart:io';

/// Optional pre-connection ICMP latency checks.
/// ICMP is sometimes filtered; a missing ping must not be called "offline".
class NodeLatency {
  static int? parseWindowsPing(String output) {
    final match = RegExp(
      r'(?:time|время|час|czas|tijd)\s*[=<]\s*(\d+)\s*(?:ms|мс)',
      caseSensitive: false,
    ).firstMatch(output);
    if (match == null) return null;
    final milliseconds = int.tryParse(match.group(1)!);
    if (milliseconds == null || milliseconds < 0 || milliseconds > 120000) {
      return null;
    }
    return milliseconds;
  }

  static String? validHost(Map<String, dynamic> node) {
    final host = node['endpoint']?.toString().trim() ?? '';
    if (host.isEmpty ||
        host.length > 253 ||
        !RegExp(r'^[A-Za-z0-9.-]+$').hasMatch(host) ||
        host.startsWith('-') ||
        host.contains('..')) {
      return null;
    }
    return host;
  }

  static Future<int?> ping(Map<String, dynamic> node) async {
    if (!Platform.isWindows) return null;
    final host = validHost(node);
    if (host == null) return null;
    try {
      final result = await Process.run('ping', [
        '-n',
        '1',
        '-w',
        '1300',
        host,
      ], runInShell: false).timeout(const Duration(seconds: 4));
      if (result.exitCode != 0) return null;
      return parseWindowsPing(result.stdout.toString());
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, int>> measure(
    List<Map<String, dynamic>> nodes,
  ) async {
    // Cap parallel measurements to avoid spawning unbounded processes.
    final measured = <String, int>{};
    final candidates = nodes.take(16).toList();
    for (var start = 0; start < candidates.length; start += 4) {
      final slice = candidates.skip(start).take(4).toList();
      final delays = await Future.wait(slice.map(ping));
      for (var i = 0; i < slice.length; i++) {
        final id = slice[i]['id']?.toString();
        if (id != null && delays[i] != null) measured[id] = delays[i]!;
      }
    }
    return measured;
  }

  /// Returns null if no server is pingable; never invent a best server.
  static String? chooseBestId(Map<String, int> delays) {
    if (delays.isEmpty) return null;
    final entries = delays.entries.toList()
      ..sort((a, b) {
        final diff = a.value.compareTo(b.value);
        return diff == 0 ? a.key.compareTo(b.key) : diff;
      });
    return entries.first.key;
  }
}
