// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/app_l10n.dart';
import 'package:klyxvpn_windows/main.dart';

void main() {
  testWidgets('Manrope is used throughout KlyxVPN button system', (
    tester,
  ) async {
    LanguageSettings.selected.value = 'uk';
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const KlyxWindowsApp());
    await tester.pump();

    final theme = Theme.of(tester.element(find.byType(KlyxHome)));
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Manrope');
    expect(theme.textTheme.bodyMedium?.fontSize, greaterThanOrEqualTo(13.5));
    expect(theme.textTheme.bodySmall?.fontSize, greaterThanOrEqualTo(12.6));
    final filled = theme.filledButtonTheme.style!;
    final outlined = theme.outlinedButtonTheme.style!;
    final textButton = theme.textButtonTheme.style!;

    expect(filled.minimumSize!.resolve({})!.height, greaterThanOrEqualTo(44));
    expect(outlined.minimumSize!.resolve({})!.height, greaterThanOrEqualTo(44));
    expect(
      textButton.minimumSize!.resolve({})!.height,
      greaterThanOrEqualTo(40),
    );
    expect(filled.textStyle!.resolve({})!.fontFamily, 'Manrope');
    expect(outlined.textStyle!.resolve({})!.fontFamily, 'Manrope');
    expect(textButton.textStyle!.resolve({})!.fontFamily, 'Manrope');
    expect(tester.takeException(), isNull);
  });
}
