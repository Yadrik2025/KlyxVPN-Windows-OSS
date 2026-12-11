import 'dart:convert';

import 'package:http/http.dart' as http;

const installedWindowsVersion = String.fromEnvironment(
  'KLYX_WINDOWS_VERSION',
  defaultValue: '0.5.30+58',
);

class ManagedWindowsStatus {
  const ManagedWindowsStatus({
    required this.releaseAvailable,
    required this.maintenance,
    required this.message,
    this.latestVersion,
    this.updateAvailable = false,
    this.downloadUrl,
  });
  final bool releaseAvailable;
  final bool maintenance;
  final String message;
  final String? latestVersion;
  final bool updateAvailable;
  final Uri? downloadUrl;
}

class ManagedWindowsRelease {
  ManagedWindowsRelease({http.Client? client})
    : _client = client ?? http.Client(),
      _owns = client == null;
  final http.Client _client;
  final bool _owns;

  static List<int>? _parseVersion(String value) {
    final match = RegExp(r'^(\d{1,9})\.(\d{1,9})\.(\d{1,9})(?:\+(\d{1,9}))?$')
        .firstMatch(value);
    if (match == null) return null;
    return [for (var i = 1; i <= 4; i++) int.parse(match.group(i) ?? '0')];
  }

  static bool _isNewer(List<int> release, List<int> installed) {
    for (var i = 0; i < release.length; i++) {
      if (release[i] != installed[i]) return release[i] > installed[i];
    }
    return false;
  }

  static Uri? _downloadUri(Object? value) {
    final uri = value is String ? Uri.tryParse(value) : null;
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.port != 443 ||
        uri.userInfo.isNotEmpty ||
        uri.hasFragment ||
        !{
          'klyx.life',
          'billing.klyx.life',
          'downloads.klyx.life',
        }.contains(uri.host) ||
        !uri.path.toLowerCase().endsWith('.exe')) {
      return null;
    }
    return uri;
  }

  Future<Map<String, dynamic>> _read(String path) async {
    final request = http.Request('GET', Uri.https('billing.klyx.life', path))
      ..followRedirects = false
      ..headers['Accept'] = 'application/json';
    final response = await _client
        .send(request)
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      await response.stream.listen((_) {}).cancel();
      throw const FormatException('Release service unavailable');
    }
    final bytes = <int>[];
    await for (final chunk in response.stream.timeout(
      const Duration(seconds: 5),
    )) {
      if (bytes.length + chunk.length > 65536) {
        throw const FormatException('Response too large');
      }
      bytes.addAll(chunk);
    }
    final data = jsonDecode(utf8.decode(bytes));
    if (data is! Map<String, dynamic> ||
        data['platform'] != 'windows' ||
        data['channel'] != 'beta') {
      throw const FormatException('Invalid release channel');
    }
    return data;
  }

  Future<ManagedWindowsStatus> check(
    String language, {
    String installedVersion = installedWindowsVersion,
  }) async {
    final results = await Future.wait([
      _read('/updates/windows/beta'),
      _read('/updates/config/windows/beta'),
    ]).timeout(const Duration(seconds: 12));
    final release = results[0], config = results[1];
    final available = release['available'];
    final maintenance = config['maintenance'];
    final revision = config['revision'];
    if (available is! bool ||
        maintenance is! bool ||
        revision is! int ||
        revision < 0) {
      throw const FormatException('Invalid channel data');
    }
    final localized =
        config['message_${['uk', 'ru'].contains(language) ? language : 'en'}'];
    final fallback = config['message_en'];
    final message = localized is String && localized.trim().isNotEmpty
        ? localized
        : fallback;
    if (message is! String || message.length > 500) {
      throw const FormatException('Invalid notice');
    }
    String? latestVersion;
    var updateAvailable = false;
    Uri? downloadUrl;
    if (available) {
      final version = release['version'];
      final build = release['build_number'];
      if (version is String) {
        final combined = !version.contains('+') && build is int && build >= 0
            ? '$version+$build'
            : version;
        final remote = _parseVersion(combined);
        final installed = _parseVersion(installedVersion);
        if (remote != null && installed != null) {
          latestVersion = combined;
          updateAvailable = _isNewer(remote, installed);
          if (updateAvailable && !maintenance) {
            downloadUrl = _downloadUri(release['download_url']);
          }
        }
      }
    }
    return ManagedWindowsStatus(
      releaseAvailable: available,
      maintenance: maintenance,
      message: message,
      latestVersion: latestVersion,
      updateAvailable: updateAvailable,
      downloadUrl: downloadUrl,
    );
  }

  void dispose() {
    if (_owns) _client.close();
  }
}
