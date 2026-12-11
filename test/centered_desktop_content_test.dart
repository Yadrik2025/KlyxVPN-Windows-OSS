import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klyxvpn_windows/main.dart';
import 'package:klyxvpn_windows/app_l10n.dart';

void main() {
  for (final size in const [
    Size(650, 450),
    Size(768, 540),
    Size(1280, 720),
    Size(1920, 1080),
    Size(2560, 1440),
  ]) {
    testWidgets('Content is centered at $size', (tester) async {
      SharedPreferences.setMockInitialValues({});
      LanguageSettings.selected.value = 'ru';
      await tester.binding.setSurfaceSize(size);
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const KlyxWindowsApp());
      await tester.pump();
      final content = find.byKey(const ValueKey('pastel-centered-content'));
      final rail = size.width >= 980
          ? 204.0
          : size.width >= 760
          ? 148.0
          : 61.2;
      final centerX = (size.width + rail) / 2;
      final home = tester.getRect(content);
      expect(home.center.dx, closeTo(centerX, 1));
      expect(
        tester.getCenter(find.byKey(const ValueKey('pastel-connect'))).dx,
        closeTo(centerX, 1),
      );
      if (home.height < size.height - 30) {
        expect(home.center.dy, closeTo(size.height / 2, 2));
      }
      for (final page in [1, 6, 2, 5, 3, 4, 0]) {
        final nav = find.byKey(ValueKey<String>('pastel-menu-$page'));
        await tester.ensureVisible(nav);
        await tester.tap(nav);
        await tester.pump();
        expect(tester.getRect(content).center.dx, closeTo(centerX, 1));
        expect(tester.takeException(), isNull, reason: '$size page $page');
      }
    });
  }
}
