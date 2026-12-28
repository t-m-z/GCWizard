// Architekturtest: Der Kern bleibt flutterfrei, kennt die App nicht und
// importiert kein anderes Tool.
//
// Warum als Test? Regeln wie ARC-001/ARC-008 sind nur so viel wert, wie sie
// geprüft werden. Kommentare werden vor der Prüfung entfernt, damit ein
// erwähnter Import in einer Erklärung nicht als Verstoß zählt.
import 'dart:io';

import 'package:test/test.dart';

// Der Kommentar-Entferner liegt im gemeinsamen Scanner (ARCH-032);
// orbidden_api_test.dart importiert ihn weiterhin von hier.
import 'support/arch_scan.dart' show stripComments;
export 'support/arch_scan.dart' show stripComments;

void main() {
  test('Kern importiert weder Flutter, App noch dart:io', () {
    final lib = Directory('lib').existsSync()
        ? Directory('lib')
        : Directory('packages/gcw_core/lib');
    final files = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in files) {
      final text = stripComments(file.readAsStringSync());
      expect(text.contains('package:flutter'), isFalse, reason: file.path);
      expect(text.contains('package:material_ui'), isFalse, reason: file.path);
      expect(text.contains('dart:ui'), isFalse, reason: file.path);
      expect(text.contains('package:gcw_app'), isFalse, reason: file.path);
      expect(text.contains('package:gcw_server'), isFalse, reason: file.path);
      expect(text.contains("import 'dart:io'"), isFalse, reason: file.path);
    }
  });

  // ARC-030: Der innere Kern (`src/`) hängt nicht von seinen Plugins ab. Die
  // generierten Listen importieren die Tool-Ordner; `src/` darf sie deshalb
  // nicht importieren, sondern bekommt sie als `Catalogs` herein.
  test('src/ importiert keine generierten Dateien (ARC-030)', () {
    final src = Directory('lib/src').existsSync()
        ? Directory('lib/src')
        : Directory('packages/gcw_core/lib/src');
    for (final file in src.listSync(recursive: true).whereType<File>()) {
      final text = stripComments(file.readAsStringSync());
      expect(text.contains('.g.dart'), isFalse, reason: file.path);
    }
  });

  // ARC-031: Die App lädt Tools einzeln (deferred). `all_tools.dart` würde
  // alle Tools ins Hauptbündel ziehen.
  test('App-Code importiert all_tools.dart nicht (ARC-031)', () {
    final app = Directory('../gcw_app/lib').existsSync()
        ? Directory('../gcw_app/lib')
        : Directory('packages/gcw_app/lib');
    for (final file in app.listSync(recursive: true).whereType<File>()) {
      final text = stripComments(file.readAsStringSync());
      expect(text.contains('all_tools.dart'), isFalse, reason: file.path);
    }
  });

  // ARCH-021 (kein Tool importiert ein anderes Tool, ARC-008) steht jetzt mit
  // Selbsttest in architecture_rules_test.dart.
  test('definition.dart bleibt logikfrei (TOOL-002/ADR-0026)', () {
    final lib = Directory('lib').existsSync()
        ? Directory('lib')
        : Directory('packages/gcw_core/lib');
    final definitions = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (file) =>
              file.path.replaceAll(r'\', '/').endsWith('/definition.dart'),
        );

    for (final file in definitions) {
      final text = stripComments(file.readAsStringSync());
      for (final line in text.split('\n')) {
        final match = RegExp(r'''import\s+['"]([^'"]+)['"]''').firstMatch(line);
        if (match == null) continue;
        final target = match.group(1)!;
        final allowed =
            target.startsWith('dart:') ||
            target.endsWith('/src/tool.dart') ||
            target.endsWith('/src/fields.dart') ||
            target == 'members_data.dart' ||
            // Reine Daten-Erweiterungspunkte (Einheiten, Konstanten …), ADR-0042.
            RegExp(r'/\w+_registry\.g\.dart$').hasMatch(target);
        if (!allowed) {
          fail('${file.path} importiert Logik: $target');
        }
      }
    }
  });
}
