import 'package:flutter_test/flutter_test.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:klyxvpn_windows/demo_main.dart';

void main() {
  testWidgets('New Design starts in safe demo state', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1350, 900));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxDemoApp());
    await tester.pump();
    expect(find.text('KlyxVPN NEW DESIGN — ОКРЕМА ДЕМОВЕРСІЯ'), findsOneWidget);
    expect(find.text('VPN ВІДКЛЮЧЕНО'), findsOneWidget);
    expect(
      find.text('Це лише перегляд інтерфейсу — без VPN-з’єднання'),
      findsOneWidget,
    );
  });
}
