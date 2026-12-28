// Architekturtest: Der Server hängt nur vom Kern ab, nie von der App/Flutter.
import 'dart:io';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_server/src/openapi.dart';
import 'package:test/test.dart';

void main() {
  test('Server importiert weder Flutter noch die App', () {
    final lib = Directory('lib').existsSync()
        ? Directory('lib')
        : Directory('packages/gcw_server/lib');
    final files = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in files) {
      final text = file.readAsStringSync();
      expect(text.contains('package:flutter'), isFalse, reason: file.path);
      expect(text.contains('package:material_ui'), isFalse, reason: file.path);
      expect(text.contains('package:gcw_app'), isFalse, reason: file.path);
    }
  });

  // ARCH-030 (ARC-033, TOOL-007): Jedes exponierte Tool steht im OpenAPI,
  // jedes ausgelassene nicht. Fehlt ein Pfad, ist die Server-Variante still
  // unvollständig.
  List<String> missingPaths(
    Iterable<ToolDefinition> tools,
    Map<String, Object?> doc,
  ) {
    final paths = (doc['paths']! as Map<String, Object?>).keys.toSet();
    return [
      for (final tool in tools)
        if ((tool.server == ServerExposure.exposed) !=
            paths.contains('/tools/${tool.id}'))
          '[ARCH-030] ${tool.id}: server=${tool.server.name}, Pfad vorhanden=${paths.contains('/tools/${tool.id}')}',
    ];
  }

  test('OpenAPI enthält genau die exponierten Tools (ARCH-030)', () {
    expect(toolDefinitions, isNotEmpty);
    expect(missingPaths(toolDefinitions, openApi(toolDefinitions)), isEmpty);
  });

  test('Selbsttest ARCH-030: fehlender Pfad wird gemeldet', () {
    final exposed = toolDefinitions.firstWhere(
      (d) => d.server == ServerExposure.exposed,
    );
    final doc = openApi(const <ToolDefinition>[]);
    expect(missingPaths([exposed], doc).single, contains(exposed.id));
  });
}
