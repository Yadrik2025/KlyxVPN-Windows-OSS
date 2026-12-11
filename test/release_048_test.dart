// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/klyx_theme.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/vpn/connection_quality.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageSettings.selected.value = 'uk';
    KlyxThemeSettings.selected.value = ThemeMode.light;
  });
  tearDown(() => KlyxThemeSettings.selected.value = ThemeMode.light);

  test('Connection quality requires fresh, real measured latency', () {
    expect(ConnectionQuality.fromLatency(null), ConnectionQuality.unknown);
    expect(ConnectionQuality.fromLatency(-1), ConnectionQuality.unknown);
    expect(ConnectionQuality.fromLatency(59), ConnectionQuality.excellent);
    expect(ConnectionQuality.fromLatency(60), ConnectionQuality.good);
    expect(ConnectionQuality.fromLatency(119), ConnectionQuality.good);
    expect(ConnectionQuality.fromLatency(120), ConnectionQuality.fair);
    expect(ConnectionQuality.fromLatency(199), ConnectionQuality.fair);
    expect(ConnectionQuality.fromLatency(200), ConnectionQuality.poor);
    expect(
      ConnectionQuality.fromLatency(30, stale: true),
      ConnectionQuality.unknown,
    );
  });
  test('Theme preference remains durable across app startup', () async {
    await KlyxThemeSettings.setMode(ThemeMode.dark);
    KlyxThemeSettings.selected.value = ThemeMode.light;
    await KlyxThemeSettings.load();
    expect(KlyxThemeSettings.selected.value, ThemeMode.dark);
    expect(
      (await SharedPreferences.getInstance()).getString(
        KlyxThemeSettings.storageKey,
      ),
      'dark',
    );
  });
  testWidgets('Dark mode survives navigation through all desktop pages', (
    tester,
  ) async {
    KlyxThemeSettings.selected.value = ThemeMode.dark;
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();
    expect(
      Theme.of(tester.element(find.byType(KlyxHome))).brightness,
      Brightness.dark,
    );
    for (final page in [1, 6, 2, 5, 3, 4, 0]) {
      final nav = find.byKey(ValueKey<String>('pastel-menu-$page'));
      await tester.ensureVisible(nav);
      await tester.tap(nav);
      await tester.pump();
      expect(
        Theme.of(tester.element(find.byType(KlyxHome))).brightness,
        Brightness.dark,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
