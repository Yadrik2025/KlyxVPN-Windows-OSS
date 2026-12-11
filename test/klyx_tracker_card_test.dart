// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klyxvpn_windows/klyx_tracker_card.dart';

void main() {
  testWidgets('denied account hides tracker control', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: KlyxTrackerCard(allowed: false))),
    );
    expect(find.byKey(const ValueKey('klyx_tracker_switch')), findsNothing);
  });
  testWidgets('entitled account sees honest disabled tracker control', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: KlyxTrackerCard(allowed: true))),
    );
    final tile = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('klyx_tracker_switch')),
    );
    expect(tile.value, isFalse);
    expect(tile.onChanged, isNull);
    expect(find.text('Separate mode not available yet'), findsOneWidget);
  });
}
