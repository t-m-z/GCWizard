// RUN-002: „lang laufend“ ist weder Tool-Art noch Definitionsfeld. Die alten
// Namen dürfen in Kern und Server nicht mehr vorkommen. (`JobController` und
// `GcwJobArea` der App sind seit Schritt 5a ebenfalls entfernt.)
import 'dart:io';

import 'package:test/test.dart';

import 'architecture_test.dart' show stripComments;

void main() {
  test('Kern und Server enthalten keine Job-Tool-API (RUN-002)', () {
    final roots = [
      for (final p in ['lib', '../gcw_server/lib'])
        if (Directory(p).existsSync()) Directory(p),
    ];
    if (roots.isEmpty) {
      roots
        ..add(Directory('packages/gcw_core/lib'))
        ..add(Directory('packages/gcw_server/lib'));
    }
    final forbidden = RegExp(
      r'\b(JobTool|longRunning|runJob|resultEvents|JobEvent|JobProgress|'
      r'JobPartial|JobDone|JobFailed)\b',
    );
    for (final root in roots) {
      for (final file in root.listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        final text = stripComments(file.readAsStringSync());
        expect(forbidden.hasMatch(text), isFalse, reason: file.path);
      }
    }
  });
}
