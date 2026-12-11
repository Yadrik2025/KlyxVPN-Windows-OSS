import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/api/klyx_api.dart';

void main() {
  test('Installation passwords use the 32-byte Base64URL mobile format', () {
    final generated = <String>{};
    for (var i = 0; i < 12; i++) {
      final value = KlyxApi.generateInstallationPassword();
      expect(value.length, 43);
      expect(RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(value), isTrue);
      generated.add(value);
    }
    expect(generated.length, 12);
  });
}
