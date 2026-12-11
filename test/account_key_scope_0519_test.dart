import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/vpn/windows_wireguard.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';

void main() {
  final legacy = 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
  final legacyPublic = 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=';
  final generated = 'CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC=';
  final generatedPublic = 'DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD=';
  test('old owner retains key, new account gets own persistent key', () async {
    FlutterSecureStorage.setMockInitialValues({
      WindowsWireGuard.privateKeyName: legacy,
    });
    var generatedCount = 0;
    final vpn = WindowsWireGuard(
      keyCommand: (cmd, [input]) async {
        if (cmd == 'genkey') {
          generatedCount++;
          return generated;
        }
        return input == legacy ? legacyPublic : generatedPublic;
      },
    );
    final a = await vpn.keys(
      accountId: 'old-user',
      registeredKeys: [legacyPublic],
    );
    final b = await vpn.keys(accountId: 'new-user', registeredKeys: []);
    final bAgain = await vpn.keys(
      accountId: 'new-user',
      registeredKeys: [generatedPublic],
    );
    expect(a.publicKey, legacyPublic);
    expect(b.publicKey, generatedPublic);
    expect(bAgain, b);
    expect(generatedCount, 1);
    expect(
      await const FlutterSecureStorage().read(
        key: WindowsWireGuard.privateKeyName,
      ),
      legacy,
    );
    expect(
      await const FlutterSecureStorage().read(
        key: WindowsWireGuard.accountKeyName('old-user'),
      ),
      legacy,
    );
    expect(
      await const FlutterSecureStorage().read(
        key: WindowsWireGuard.accountKeyName('new-user'),
      ),
      generated,
    );
    expect(() => WindowsWireGuard.accountKeyName(''), throwsStateError);
    expect(() => WindowsWireGuard.accountKeyName('../other'), throwsStateError);
  });

  test('409 device errors are distinct and no raw detail is echoed', () {
    expect(
      KlyxApi.errorMessage(409, '{"detail":"Public key already registered"}'),
      'Ключ пристрою вже зареєстрований в іншому акаунті.',
    );
    expect(
      KlyxApi.errorMessage(409, '{"detail":"Device limit reached"}'),
      'Досягнуто ліміту пристроїв тарифу.',
    );
    expect(
      KlyxApi.errorMessage(409, '{"detail":"private-secret"}'),
      isNot(contains('private-secret')),
    );
  });
}
