import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Windows linker embeds requireAdministrator in the EXE UAC manifest',
    () {
      final cmake = File('windows/runner/CMakeLists.txt').readAsStringSync();
      expect(cmake, contains("/MANIFESTUAC:level='requireAdministrator'"));
      final manifest = File('windows/runner/runner.exe.manifest')
          .readAsStringSync();
      expect(manifest, contains('PerMonitorV2'));
      // The default VS manifest owns requestedExecutionLevel. Duplicating it
      // in the additional DPI manifest breaks mt.exe resource merging.
      expect(manifest, isNot(contains('<requestedExecutionLevel')));
    },
  );

  test('Installer is elevated and supplies ordinary desktop and Start Menu shortcuts', () {
    final nsi = File('installer/KlyxVPN-Setup.nsi').readAsStringSync();
    expect(nsi, contains('RequestExecutionLevel admin'));
    expect(nsi, contains(r'CreateShortCut "$DESKTOP\KlyxVPN.lnk"'));
    expect(nsi, contains(r'CreateShortCut "$SMPROGRAMS\KlyxVPN\KlyxVPN.lnk"'));
    // No separate "Run as administrator" menu action or task-scheduler bypass
    // is necessary: the Windows EXE manifest triggers UAC itself.
    expect(nsi, isNot(contains('schtasks')));
  });
}
