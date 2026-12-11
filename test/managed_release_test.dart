import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klyxvpn_windows/api/managed_release.dart';

http.Response reply(Map<String, dynamic> map) =>
    http.Response.bytes(utf8.encode(jsonEncode(map)), 200);
Map<String, dynamic> config() => {
  'platform': 'windows',
  'channel': 'beta',
  'maintenance': true,
  'revision': 1,
  'message_uk': 'Роботи',
  'message_ru': '',
  'message_en': 'Maintenance',
};
void main() {
  test('reads channel status and localized notice, no redirects', () async {
    final service = ManagedWindowsRelease(
      client: MockClient((request) async {
        expect(request.url.origin, 'https://billing.klyx.life');
        expect(request.followRedirects, false);
        return request.url.path.contains('/config/')
            ? reply(config())
            : reply({
                'platform': 'windows',
                'channel': 'beta',
                'available': false,
              });
      }),
    );
    final info = await service.check('uk');
    expect(info.releaseAvailable, false);
    expect(info.maintenance, true);
    expect(info.message, 'Роботи');
    expect((await service.check('ru')).message, 'Maintenance');
  });
  test('rejects unexpected platform', () async {
    final service = ManagedWindowsRelease(
      client: MockClient(
        (request) async => reply({
          'platform': 'android',
          'channel': 'beta',
          'available': false,
        }),
      ),
    );
    await expectLater(service.check('en'), throwsFormatException);
  });
  test('rejects redirect', () async {
    final service = ManagedWindowsRelease(
      client: MockClient(
        (request) async => http.Response(
          '',
          302,
          headers: {'location': 'https://example.invalid'},
        ),
      ),
    );
    await expectLater(service.check('en'), throwsFormatException);
  });
  test('only offers a newer build from the official Windows channel', () async {
    var maintenance = false;
    var url = 'https://klyx.life/downloads/KlyxVPN-Setup.exe';
    final service = ManagedWindowsRelease(
      client: MockClient((request) async {
        return request.url.path.contains('/config/')
            ? reply({...config(), 'maintenance': maintenance})
            : reply({
                'platform': 'windows',
                'channel': 'beta',
                'available': true,
                'version': '0.5.30',
                'build_number': 58,
                'download_url': url,
              });
      }),
    );
    final previous = await service.check('en', installedVersion: '0.5.30+57');
    expect(previous.latestVersion, '0.5.30+58');
    expect(previous.updateAvailable, true);
    expect(previous.downloadUrl, Uri.parse(url));
    expect((await service.check('en')).downloadUrl, isNull);

    maintenance = true;
    expect(
      (await service.check('en', installedVersion: '0.5.30+57')).downloadUrl,
      isNull,
    );
    maintenance = false;
    url = 'https://klyx.life.example.invalid/setup.exe';
    expect(
      (await service.check('en', installedVersion: '0.5.30+57')).downloadUrl,
      isNull,
    );
  });
}
