// Architekturwächter für die Tool-Seite (UIX-KIT-015).
//
// Warum ein Quelltext-Test? Die Registry ist nur dann ein Erweiterungspunkt,
// wenn die Seite die Feld-Widgets nicht selbst kennt. Ein Import oder ein
// Widget-Name in `tool_page.dart` würde die Regel still verletzen.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Findet die Datei unabhängig davon, ob der Test im Paket oder im
/// Prototyp-Wurzelverzeichnis gestartet wurde.
File _pkgFile(String relative) {
  for (final candidate in [relative, 'packages/gcw_app/$relative']) {
    final file = File(candidate);
    if (file.existsSync()) return file;
  }
  throw StateError('Nicht gefunden: $relative');
}

void main() {
  test('Tool-Seite baut keine Feld-Widgets selbst', () {
    final source = _pkgFile('lib/src/tool_page.dart').readAsStringSync();
    expect(source.contains('GcwCoordinateField'), isFalse);
    expect(source.contains('GcwMultiSelectField'), isFalse);
    expect(source.contains('fields/coordinate_field.dart'), isFalse);
    expect(source.contains('fields/multi_select_field.dart'), isFalse);
  });

  test('Feld-Renderer liegen in einer eigenen Datei', () {
    expect(_pkgFile('lib/src/fields/field_renderer.dart').existsSync(), isTrue);
  });
}
