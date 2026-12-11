// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/klyx_shield_card.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'Shield opt-in is OFF by default and never claims filtering active',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: KlyxShieldCard())),
      );
      await tester.pumpAndSettle();
      expect(KlyxShieldCard.requiresHealthyNode, isTrue);
      expect(find.byKey(const ValueKey('klyx_shield_request')), findsOneWidget);
      final toggle = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(toggle.value, isFalse);
      expect(find.textContaining('regular DNS'), findsOneWidget);
      expect(
        find.textContaining('browser Secure DNS and DNS-over-HTTPS'),
        findsOneWidget,
      );
      expect(
        find.textContaining('IPv6 protection and DNS leak prevention'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Shield session status is shown only when confirmed by parent', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: KlyxShieldCard(sessionUsesShieldDns: true)),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('selected for this VPN session'),
      findsOneWidget,
    );
    expect(
      find.textContaining('does not certify leak protection'),
      findsOneWidget,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: KlyxShieldCard(sessionUsesShieldDns: false)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('selected for this VPN session'), findsNothing);
  });

  testWidgets('Turning off an active Shield DNS needs a VPN reconnect', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: KlyxShieldCard(sessionUsesShieldDns: true)),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Turning off Klyx Shield takes effect'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('klyx_shield_request')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Turning off Klyx Shield takes effect'),
      findsNothing,
    );
    expect(
      find.textContaining('selected for this VPN session'),
      findsOneWidget,
    );
    expect(
      find.textContaining('DNS failure during an active session'),
      findsOneWidget,
    );
  });

  testWidgets('Shield stores only an opt-in preference, not DNS settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: KlyxShieldCard())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('klyx_shield_request')));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(KlyxShieldCard.preferenceKey), isTrue);
    expect(prefs.getKeys(), contains(KlyxShieldCard.preferenceKey));
    expect(prefs.getKeys().length, 1);
    expect(find.textContaining('After reconnecting'), findsOneWidget);
  });
}
