// ignore: deprecated_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:klyxvpn_windows/vpn/node_access.dart';

void main() {
  const free = <String, dynamic>{
    'id': 'node-1',
    'country_code': 'PL',
    'status': 'configured',
  };
  const premium = <String, dynamic>{
    'id': 'node-deadbeef12345678',
    'tier': 'premium',
    'available_for_account': false,
  };

  test('Legacy accessible nodes remain selectable', () {
    expect(NodeAccess.canChoose(free), isTrue);
    expect(
      NodeAccess.canChoose({...free, 'available_for_account': true}),
      isTrue,
    );
  });

  test('Cannot select unauthorized premium or platform-restricted nodes', () {
    expect(NodeAccess.canChoose(premium), isFalse);
    expect(
      NodeAccess.canChoose({...premium}..remove('available_for_account')),
      isFalse,
    );
    expect(
      NodeAccess.canChoose({...premium, 'available_for_account': true}),
      isTrue,
    );
    expect(
      NodeAccess.canChoose({...free, 'available_for_account': false}),
      isFalse,
    );
  });

  test('Explicitly disabled location cannot be selected even if entitlement is true', () {
    expect(NodeAccess.canChoose({...free, 'enabled': false, 'available_for_account': true}), isFalse);
    expect(NodeAccess.canChoose({...free, 'enabled': 0}), isFalse);
    expect(NodeAccess.canChoose({...free, 'enabled': true}), isTrue);
  });

  test('Maintenance, invalid and offline servers are not selectable', () {
    expect(NodeAccess.canChoose({...free, 'maintenance': true}), isFalse);
    expect(NodeAccess.canChoose({...free, 'maintenance': 1}), isFalse);
    expect(NodeAccess.canChoose({...free, 'status': 'offline'}), isFalse);
    expect(NodeAccess.canChoose({...free, 'id': ''}), isFalse);
  });

  test('Locked labels are localized', () {
    expect(NodeAccess.message(premium, const Locale('uk')), 'Потрібен Premium');
    expect(NodeAccess.message(premium, const Locale('ru')), 'Нужен Premium');
    expect(NodeAccess.message(premium, const Locale('en')), 'Premium required');
    expect(
      NodeAccess.message({...free, 'maintenance': true}, const Locale('en')),
      'Maintenance',
    );
  });
}
