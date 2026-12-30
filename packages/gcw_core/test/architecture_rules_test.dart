// Architekturwächter ARCH-017 bis ARCH-032 (Spec 18-architekturqualitaet.md, Abschnitt 6).
//
// Der Test liest die Quelltexte aller drei Pakete (`lib/`, `pubspec.yaml`) und
// prüft die Abhängigkeitsregel, den Tool-Ordner-Vertrag, Wrapper, Textschlüssel,
// Zyklen, IDs und verbotene APIs. Jede Regel hat zwei Teile:
//   1. „Prototyp“: der echte Quelltext hat keine Verstöße (Meldung = Datei + Regel-ID),
//   2. „Selbsttest“: der Scanner meldet einen Verstoß in einem Beispielstring.
// Ohne Teil 2 könnte ein kaputter Scanner still „alles gut“ melden.
import 'dart:io';

import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import '../tool/gen.dart';
import 'support/arch_scan.dart';

/// ARCH-023: Wrapper-Tabelle. Neues externes Paket in `gcw_app` = neue Zeile
/// (mit Begründung in `packages/README.md`), sonst ist dieser Test rot.
const appWrappers = {
  // NAV-001: nur im Ordner `app/`.
  'go_router': ['gcw_app/lib/app/router.dart'],
  'url_launcher': ['gcw_app/lib/platform/open_url.dart'],
  'file_picker': ['gcw_app/lib/platform/files.dart'],
  'audio_decoder': ['gcw_app/lib/platform/sound.dart'],
  'audioplayers': ['gcw_app/lib/platform/sound_player.dart'],
  'location': ['gcw_app/lib/platform/location.dart'],
  'flutter_map': ['gcw_app/lib/platform/map/flutter_map_surface.dart'],
  'latlong2': ['gcw_app/lib/platform/map/flutter_map_surface.dart'],
  // Teil des SDK: Pfad-Adressen im Web (NAV-013).
  'flutter_web_plugins': ['gcw_app/lib/platform/url_strategy.dart'],
  'shared_preferences': ['gcw_app/lib/src/prefs_key_value_store.dart'],
};

void expectNoViolations(List<Violation> found) {
  final result = applyExceptions(found, archExceptions);
  expect(result.open.map((v) => v.toString()).toList(), isEmpty);
}

void main() {
  final sources = loadLibSources();
  final packages = packagesDir();
  List<Violation> scan(
    List<Violation> Function(String file, String source) rule,
  ) => [for (final e in sources.entries) ...rule(e.key, e.value)];

  test(
    'Scanner sieht alle drei Pakete (Selbstschutz gegen leeres Scannen)',
    () {
      expect(
        sources.keys.where((f) => f.startsWith('gcw_core/lib/src/')),
        isNotEmpty,
      );
      expect(
        sources.keys.where((f) => f.startsWith('gcw_core/lib/tools/')).length,
        greaterThan(20),
      );
      expect(
        sources.keys.where((f) => f.startsWith('gcw_app/lib/')),
        isNotEmpty,
      );
      expect(
        sources.keys.where((f) => f.startsWith('gcw_server/lib/')),
        isNotEmpty,
      );
    },
  );

  group('ARCH-017/018/019 Importgrenzen', () {
    test('Prototyp hält die Grenzen ein', () {
      expectNoViolations(scan(importBoundaryViolations));
    });
    test('Selbsttest: Kern mit flutter, dart:ui, dart:io, fremdem Paket', () {
      for (final uri in [
        'package:flutter/widgets.dart',
        'dart:ui',
        'dart:io',
        'dart:isolate', // nur im Server erlaubt (ARCH-019, ADR-0053)
        'package:meta/meta.dart',
        'package:gcw_app/x.dart',
      ]) {
        final v = importBoundaryViolations(
          'gcw_core/lib/src/a.dart',
          "import '$uri';",
        );
        expect(v.single.rule, 'ARCH-017', reason: uri);
        expect(v.single.toString(), contains('gcw_core/lib/src/a.dart:1'));
      }
      expect(
        importBoundaryViolations(
          'gcw_core/lib/src/a.dart',
          "import 'dart:async';\nimport 'b.dart';",
        ),
        isEmpty,
      );
    });
    test('Selbsttest: Server nur Kern, dart:io und dart:isolate', () {
      expect(
        importBoundaryViolations(
          'gcw_server/lib/s.dart',
          "import 'dart:io';\nimport 'dart:isolate';\nimport 'package:gcw_core/gcw_core.dart';",
        ),
        isEmpty,
      );
      expect(
        importBoundaryViolations(
          'gcw_server/lib/s.dart',
          "import 'package:shelf/shelf.dart';",
        ).single.rule,
        'ARCH-019',
      );
      expect(
        importBoundaryViolations(
          'gcw_server/lib/s.dart',
          "import 'dart:ui';",
        ).single.rule,
        'ARCH-019',
      );
      expect(
        importBoundaryViolations(
          'gcw_server/lib/s.dart',
          "import 'package:gcw_core/src/tool.dart';",
        ).single.rule,
        'ARCH-018',
      );
    });
    test('Selbsttest: App greift nicht in src/ oder tools/ und kennt den Server nicht', () {
      for (final uri in [
        'package:gcw_core/src/tool.dart',
        'package:gcw_core/tools/science/colors/run.dart',
        'package:gcw_core/all_tools.dart',
      ]) {
        expect(
          importBoundaryViolations(
            'gcw_app/lib/a.dart',
            "import '$uri';",
          ).single.rule,
          'ARCH-018',
          reason: uri,
        );
      }
      expect(
        importBoundaryViolations(
          'gcw_app/lib/a.dart',
          "import 'package:gcw_server/server.dart';",
        ).single.rule,
        'ARCH-001',
      );
      expect(
        importBoundaryViolations(
          'gcw_app/lib/a.dart',
          "import 'package:gcw_core/gcw_core.dart';",
        ),
        isEmpty,
      );
    });
    test('Selbsttest: Kommentar ist kein Import', () {
      expect(
        importBoundaryViolations(
          'gcw_core/lib/a.dart',
          "// import 'dart:io';\n/* import 'dart:ui'; */",
        ),
        isEmpty,
      );
    });
    test('pubspec.yaml: Kern nur freigegebene, Server nur gcw_core, App nur bekannte Pakete', () {
      String yaml(String pkg) =>
          File('${packages.path}/$pkg/pubspec.yaml').readAsStringSync();
      expectNoViolations([
        ...dependencyViolations(
          'gcw_core/pubspec.yaml',
          yaml('gcw_core'),
          // Bild-ZIPs der Symboltabellen (ADR-0011), Akzente, Bilddateien
          // (ADR-0011), QR-Codes (NAV-032)
          {'archive', 'diacritic', 'image', 'pointycastle', 'qr', 'zxing_lib'},
          {},
        ),
        ...dependencyViolations('gcw_server/pubspec.yaml', yaml('gcw_server'), {
          'gcw_core',
        }, {}),
        ...dependencyViolations('gcw_app/pubspec.yaml', yaml('gcw_app'), {
          'flutter',
          'gcw_core',
          'material_ui',
        }, appWrappers),
      ]);
    });
    test('Selbsttest: pubspec mit unbekannter Abhängigkeit', () {
      const yaml =
          'name: x\ndependencies:\n  gcw_core:\n    path: ..\n  shelf: ^1.0.0\ndev_dependencies:\n  test: ^1.0.0\n';
      expect(pubspecDependencies(yaml), {'gcw_core', 'shelf'});
      expect(
        dependencyViolations('p/pubspec.yaml', yaml, {
          'gcw_core',
        }, {}).single.message,
        contains('shelf'),
      );
    });
  });

  group('ARCH-020 Tool-Ordner-Vertrag', () {
    test(
      'Prototyp: jeder Tool-Ordner ist vollständig und passt zu id/category',
      () {
        final tools = sources.keys
            .where((f) => f.startsWith('gcw_core/lib/tools/'))
            .toList();
        final files = [
          for (final f in tools) f.substring('gcw_core/lib/tools/'.length),
        ];
        // Nicht-Dart-Dateien (ARB, Assets) kommen aus dem Dateisystem.
        final dir = Directory('${packages.path}/gcw_core/lib/tools');
        final all = [
          for (final e in dir.listSync(recursive: true))
            if (e is File)
              e.path.replaceAll(r'\', '/').split('gcw_core/lib/tools/').last,
        ];
        expect(all.length, greaterThanOrEqualTo(files.length));
        final found = [
          ...toolFolderViolations(all),
          for (final f in tools)
            if (f.endsWith('/definition.dart'))
              ...definitionFolderViolations(f, sources[f]!),
        ];
        expectNoViolations(found);
      },
    );
    test('Selbsttest: fehlende Dateien, falscher Ordner, lose Datei', () {
      final v = toolFolderViolations([
        'crypto/x/definition.dart',
        'crypto/x/run.dart',
        'crypto/x/misc/a.dart',
        'crypto/loose.dart',
        'crypto/_common/definition.dart',
        'Crypto/y/definition.dart',
        'symbol_tables/z/run.dart',
      ]);
      final text = v.map((e) => e.toString()).join('\n');
      expect(text, contains('Pflichtdatei fehlt: model.dart'));
      expect(text, contains('Pflichtdatei fehlt: l10n/en.arb'));
      expect(text, contains('unbekannter Unterordner: misc/'));
      expect(text, contains('direkt in der Kategorie'));
      expect(text, contains('`_common` ist kein Tool'));
      expect(text, contains('nicht snake_case'));
      expect(text, contains('Pflichtdatei fehlt: assets/logo.png'));
      expect(text, contains('Symboltabelle ohne `run.dart` erwartet'));
      expect(v.every((e) => e.rule == 'ARCH-020'), isTrue);
    });
    test('Selbsttest: id und category müssen zum Ordner passen', () {
      const file = 'gcw_core/lib/tools/crypto/rot/definition.dart';
      expect(
        definitionFolderViolations(
          file,
          "const d = ToolDefinition(id: 'rot', category: 'crypto');",
        ),
        isEmpty,
      );
      expect(
        definitionFolderViolations(
          file,
          "const d = ToolDefinition(id: 'other', category: 'math');",
        ),
        hasLength(2),
      );
    });
  });

  group('ARCH-021 kein Tool importiert ein anderes Tool', () {
    test('Prototyp', () => expectNoViolations(scan(crossToolViolations)));
    test('Selbsttest: anderes Tool, fremdes _common, eigenes _common, eigener Ordner', () {
      const own = 'gcw_core/lib/tools/crypto/a/run.dart';
      expect(
        crossToolViolations(own, "import '../b/model.dart';").single.rule,
        'ARCH-021',
      );
      expect(
        crossToolViolations(
          own,
          "import 'package:gcw_core/tools/math/c/model.dart';",
        ),
        hasLength(1),
      );
      expect(
        crossToolViolations(
          own,
          "import 'package:gcw_core/tools/math/_common/x.dart';",
        ),
        hasLength(1),
      );
      expect(
        crossToolViolations(
          own,
          "import '../_common/x.dart';\nimport 'model.dart';\nimport 'logic/z.dart';",
        ),
        isEmpty,
      );
    });
    test(
      'opensTools nennt nur IDs bekannter Tools (kein Import, TOOL-051)',
      () {
        final ids = toolDefinitions.map((d) => d.id).toSet();
        for (final d in toolDefinitions) {
          for (final target in d.opensTools) {
            expect(
              ids,
              contains(target),
              reason: '[ARCH-021] ${d.id}.opensTools',
            );
          }
        }
      },
    );
  });

  group('ARCH-022 keine zentrale Datei hängt von Tools ab', () {
    test(
      'Prototyp: nur *.g.dart importieren Tool-Ordner',
      () => expectNoViolations(scan(centralDependencyViolations)),
    );
    test('Selbsttest', () {
      expect(
        centralDependencyViolations(
          'gcw_core/lib/registry.dart',
          "import 'tools/science/colors/run.dart';",
        ).single.rule,
        'ARCH-022',
      );
      expect(
        centralDependencyViolations(
          'gcw_core/lib/tool_entries.g.dart',
          "import 'tools/science/colors/run.dart';",
        ),
        isEmpty,
      );
      expect(
        centralDependencyViolations(
          'gcw_core/lib/tools/science/colors/run.dart',
          "import 'model.dart';",
        ),
        isEmpty,
      );
    });
    test('der Generator erzeugt die Liste (ein Eintrag je Tool-Ordner)', () {
      final runs = sources.keys
          .where(
            (f) =>
                f.endsWith('/run.dart') && f.startsWith('gcw_core/lib/tools/'),
          )
          .length;
      expect(
        toolEntries.length,
        runs,
        reason: '[ARCH-022] Generator ausführen',
      );
    });
  });

  group('ARCH-023 Wrapper für externe Pakete', () {
    test('Prototyp', () {
      expectNoViolations(scan((f, s) => wrapperViolations(f, s, appWrappers)));
    });
    test('Selbsttest: Paket in falscher Datei', () {
      const import =
          "import 'package:shared_preferences/shared_preferences.dart';";
      expect(
        wrapperViolations(
          'gcw_app/lib/src/page.dart',
          import,
          appWrappers,
        ).single.rule,
        'ARCH-023',
      );
      expect(
        wrapperViolations(
          appWrappers['shared_preferences']!.first,
          import,
          appWrappers,
        ),
        isEmpty,
      );
      expect(
        wrapperViolations(
          'gcw_app/lib/main.dart',
          "import 'package:flutter/widgets.dart';\nimport 'package:material_ui/material_ui.dart';",
          appWrappers,
        ),
        isEmpty,
      );
    });
    test('jede Wrapper-Datei existiert und nutzt ihr Paket noch', () {
      for (final e in appWrappers.entries) {
        for (final file in e.value) {
          expect(
            sources[file],
            contains('package:${e.key}/'),
            reason: '[ARCH-023] $file',
          );
        }
      }
    });
  });

  group('ARCH-024 Textschlüssel statisch, en vollständig', () {
    test('Prototyp: keine zusammengesetzten Schlüssel', () {
      expectNoViolations(
        scan(
          (f, s) =>
              f.endsWith('.g.dart') ? const [] : composedKeyViolations(f, s),
        ),
      );
    });
    test(
      'Selbsttest: zusammengesetzte Schlüssel, Widget-Schlüssel erlaubt',
      () {
        expect(
          composedKeyViolations('f.dart', "final k = 'tool.' + id;"),
          hasLength(1),
        );
        expect(
          composedKeyViolations('f.dart', "final k = 'tool.\$id';"),
          hasLength(1),
        );
        expect(
          composedKeyViolations('f.dart', "final k = 'error_\${code}';"),
          hasLength(1),
        );
        expect(
          composedKeyViolations('f.dart', "final k = 'error_\$code';"),
          hasLength(1),
        );
        expect(
          composedKeyViolations('f.dart', "key: ValueKey('tool.\${t.id}'),"),
          isEmpty,
        );
        expect(composedKeyViolations('f.dart', "// 'tool.' + id"), isEmpty);
        expect(
          composedKeyViolations('f.dart', "final k = 'tool.rot13';"),
          isEmpty,
        );
      },
    );
    test('jeder statische Schlüssel einer Definition steht in en', () {
      final missing = <Violation>[];
      for (final e in sources.entries) {
        final name = e.key.split('/').last;
        if (!e.key.startsWith('gcw_core/lib/tools/') ||
            (name != 'definition.dart' && name != 'members_data.dart'))
          continue;
        for (final key in keyLiterals(e.value)) {
          if (!englishTexts.containsKey(key)) {
            missing.add(
              Violation('ARCH-024', e.key, 'Schlüssel `$key` fehlt in en.arb'),
            );
          }
        }
      }
      expectNoViolations(missing);
    });
    test('Selbsttest: keyLiterals findet Schlüssel, aber keine IDs', () {
      expect(
        keyLiterals(
          "id: 'rot13', titleKey: 'tool.rot13', e: 'error_x', Choice('a', 'member.a')",
        ),
        {'tool.rot13', 'error_x', 'member.a'},
      );
      expect(keyLiterals("import 'members_data.dart'; a: 'x.json'"), isEmpty);
    });
    test(
      'de enthält nur Schlüssel aus en und deckt en vollständig ab',
      () async {
        final de = await loadTexts('de');
        final unknown = de.keys.where((k) => !englishTexts.containsKey(k));
        final untranslated = englishTexts.keys.where((k) => !de.containsKey(k));
        expect(
          unknown,
          isEmpty,
          reason: '[ARCH-024] unbekannte Schlüssel in de (L10N-025)',
        );
        expect(
          untranslated,
          isEmpty,
          reason: '[ARCH-024] in de nicht übersetzt (Prototyp-Stand; Fallback auf en wäre erlaubt, L10N-008)',
        );
      },
    );
  });

  group('ARCH-025 keine Importzyklen', () {
    test('Prototyp: ein Graph je Paket ohne Zyklus', () {
      final graph = importGraph(sources);
      expect(
        graph.values.expand((e) => e).length,
        greaterThan(100),
        reason: 'Graph nicht leer',
      );
      final cycle = findCycle(graph);
      expect(
        cycle,
        isNull,
        reason: '[ARCH-025] Zyklus: ${cycle?.join(' -> ')}',
      );
    });
    test('Selbsttest: Zyklus wird gefunden, DAG nicht', () {
      expect(
        findCycle({
          'a': {'b'},
          'b': {'c'},
          'c': {'a'},
        }),
        ['a', 'b', 'c', 'a'],
      );
      expect(
        findCycle({
          'a': {'b', 'c'},
          'b': {'c'},
          'c': <String>{},
        }),
        isNull,
      );
    });
    test('Selbsttest: importGraph löst relative und Paket-Importe auf', () {
      final g = importGraph({
        'gcw_core/lib/a.dart': "import 'src/b.dart';",
        'gcw_core/lib/src/b.dart': "import 'package:gcw_core/a.dart';",
      });
      expect(findCycle(g), isNotNull);
    });
  });

  group('ARCH-026 IDs eindeutig und snake_case', () {
    test('Prototyp: Tool-, Feld-, Mitglieds- und Gruppen-IDs', () {
      final found = <Violation>[];
      final toolIds = <String>{};
      for (final d in toolDefinitions) {
        final where = 'tool `${d.id}`';
        if (!snakeCase.hasMatch(d.id))
          found.add(Violation('ARCH-026', where, 'Tool-ID nicht snake_case'));
        if (!toolIds.add(d.id))
          found.add(Violation('ARCH-026', where, 'Tool-ID doppelt'));
        final fieldIds = <String>{};
        for (final f in d.body.fields) {
          if (!snakeCase.hasMatch(f.id))
            found.add(
              Violation(
                'ARCH-026',
                where,
                'Feld-ID `${f.id}` nicht snake_case',
              ),
            );
          if (!fieldIds.add(f.id))
            found.add(
              Violation('ARCH-026', where, 'Feld-ID `${f.id}` doppelt'),
            );
        }
        final body = d.body;
        if (body is FamilyBody) {
          final members = <String>{};
          for (final m in body.members) {
            if (!snakeCase.hasMatch(m.id))
              found.add(
                Violation(
                  'ARCH-026',
                  where,
                  'Mitglieds-ID `${m.id}` nicht snake_case',
                ),
              );
            if (!members.add(m.id))
              found.add(
                Violation('ARCH-026', where, 'Mitglieds-ID `${m.id}` doppelt'),
              );
          }
        }
        for (final g in d.groups) {
          if (!g.startsWith('group.') || !snakeCase.hasMatch(g.substring(6))) {
            found.add(
              Violation(
                'ARCH-026',
                where,
                'Gruppen-ID `$g` entspricht nicht `group.<snake_case>`',
              ),
            );
          }
        }
      }
      expect(toolIds, isNotEmpty);
      expectNoViolations(found);
    });
    test('Selbsttest: snake_case-Muster', () {
      for (final ok in ['rot13', 'multi_tool', 'a', 'base_64']) {
        expect(snakeCase.hasMatch(ok), isTrue, reason: ok);
      }
      for (final bad in ['Rot13', 'multiTool', '_x', 'a__b', 'a-b', '1a', '']) {
        expect(snakeCase.hasMatch(bad), isFalse, reason: bad);
      }
    });
  });

  group('ARCH-027 Tool-Art passt zur Definition', () {
    test('Prototyp: codec: true ⇔ CodecTool (Quelltext und Laufzeit)', () {
      final found = <Violation>[];
      for (final e in sources.entries) {
        if (!e.key.startsWith('gcw_core/lib/tools/') ||
            !e.key.endsWith('/definition.dart'))
          continue;
        final run =
            sources[e.key.replaceFirst('/definition.dart', '/run.dart')];
        if (run == null) continue; // fehlende run.dart meldet ARCH-020
        found.addAll(codecViolations(e.key, e.value, run));
      }
      for (final entry in toolEntries) {
        if ((entry.tool is CodecTool) != entry.definition.codec) {
          found.add(
            Violation(
              'ARCH-027',
              'tool `${entry.id}`',
              'Laufzeit: Tool-Art und `codec` widersprechen sich',
            ),
          );
        }
      }
      expectNoViolations(found);
    });
    test('Selbsttest: beide Richtungen des Widerspruchs', () {
      expect(
        codecViolations(
          'f',
          'codec: true,',
          'class A extends CalcTool<M> {}',
        ).single.rule,
        'ARCH-027',
      );
      expect(
        codecViolations(
          'f',
          'id: "x",',
          'class A extends CodecTool<M> {}',
        ).single.rule,
        'ARCH-027',
      );
      expect(
        codecViolations('f', 'codec: true,', 'class A extends CodecTool<M> {}'),
        isEmpty,
      );
      expect(
        codecViolations(
          'f',
          '// codec: true',
          'class A extends CalcTool<M> {}',
        ),
        isEmpty,
      );
    });
  });

  group('ARCH-028 generierte Dateien aktuell', () {
    test('dart run tool/gen.dart --check ist grün', () {
      final result = Process.runSync(Platform.resolvedExecutable, [
        'run',
        'tool/gen.dart',
        '--check',
      ], workingDirectory: '${packages.path}/gcw_core');
      expect(
        result.exitCode,
        0,
        reason: '[ARCH-028] ${result.stdout}${result.stderr}'
            .split('\n')
            .take(8)
            .join('\n'),
      );
    });
  });

  group('ARCH-029 verbotene APIs', () {
    test('Prototyp: kein print, dynamic, debugPrint, dart:mirrors', () {
      expectNoViolations(scan(forbiddenApiViolations));
    });
    test('Selbsttest', () {
      expect(
        forbiddenApiViolations(
          'gcw_core/lib/a.dart',
          "import 'dart:mirrors';",
        ).single.rule,
        'ARCH-029',
      );
      expect(
        forbiddenApiViolations('gcw_core/lib/a.dart', 'void f() { print(1); }'),
        hasLength(1),
      );
      expect(
        forbiddenApiViolations('gcw_core/lib/a.dart', 'dynamic x;'),
        hasLength(1),
      );
      expect(
        forbiddenApiViolations(
          'gcw_server/lib/a.dart',
          'void f() => debugPrint("x");',
        ),
        hasLength(1),
      );
      expect(
        forbiddenApiViolations('gcw_app/lib/a.dart', 'dynamic x;'),
        isEmpty,
      );
      expect(
        forbiddenApiViolations('gcw_app/lib/a.dart', 'print(1);'),
        hasLength(1),
      );
      expect(
        forbiddenApiViolations(
          'gcw_core/lib/a.dart',
          '// print(1); dynamic\nfoo.print(2);',
        ),
        isEmpty,
      );
    });
  });

  group('ARCH-033 Views und Maler nur über die generierte, deferred Datei', () {
    test('Prototyp', () => expectNoViolations(scan(viewImportViolations)));
    test(
      'Selbsttest: handgeschriebener Import, fremder Ordner, nicht deferred',
      () {
        const view = "import '../tools/science/colors/view.dart';";
        expect(
          viewImportViolations('gcw_app/lib/src/page.dart', view).single.rule,
          'ARCH-033',
        );
        expect(
          viewImportViolations(
            'gcw_app/lib/src/page.dart',
            "import 'package:gcw_app/tools/symbol_tables/puzzle/painter.dart';",
          ),
          hasLength(1),
        );
        // fremder Tool-Ordner: verboten, eigener Ordner: erlaubt
        expect(
          viewImportViolations(
            'gcw_app/lib/tools/files/wherigo/view.dart',
            "import '../../science/colors/view.dart';",
          ),
          hasLength(1),
        );
        expect(
          viewImportViolations(
            'gcw_app/lib/tools/symbol_tables/puzzle/painter.dart',
            "import 'view.dart';",
          ),
          isEmpty,
        );
        // generierte Datei: deferred ja, sonst Verstoß
        const gen = 'gcw_app/lib/tools/generated/custom_views.g.dart';
        expect(
          viewImportViolations(
            gen,
            "import '../science/colors/view.dart' deferred as v0;",
          ),
          isEmpty,
        );
        expect(
          viewImportViolations(
            gen,
            "import '../science/colors/view.dart' as v0;",
          ).single.rule,
          'ARCH-033',
        );
        expect(
          viewImportViolations(gen, "import '../../src/views/tool_view.dart';"),
          isEmpty,
        );
        expect(viewImportViolations('gcw_core/lib/a.dart', view), isEmpty);
      },
    );
  });

  group('ARCH-034 keine Handliste der Tools mit View/Maler', () {
    final generated =
        sources['gcw_app/lib/tools/generated/custom_views.g.dart'] ?? '';
    final ids = generatedViewIds(generated);
    test(
      'Prototyp: kein handgeschriebenes File zählt ≥ 2 solcher Tools auf',
      () {
        expect(
          ids,
          containsAll(['colors', 'wherigo', 'symboltables_puzzle']),
          reason: 'Generat gelesen',
        );
        expectNoViolations(scan((f, s) => handListViolations(f, s, ids)));
      },
    );
    test('Selbsttest: Map mit zwei IDs, eine ID, Generat und Tool-Ordner ausgenommen', () {
      const map = "const m = {'colors': A(), 'wherigo': B()};";
      expect(
        handListViolations('gcw_app/lib/src/m.dart', map, ids).single.rule,
        'ARCH-034',
      );
      expect(
        handListViolations(
          'gcw_app/lib/src/m.dart',
          "final x = 'colors';",
          ids,
        ),
        isEmpty,
      );
      expect(
        handListViolations(
          'gcw_app/lib/src/m.dart',
          "// 'colors' 'wherigo'",
          ids,
        ),
        isEmpty,
      );
      expect(
        handListViolations('gcw_app/lib/tools/generated/x.g.dart', map, ids),
        isEmpty,
      );
      expect(
        handListViolations(
          'gcw_core/lib/tools/science/colors/definition.dart',
          map,
          ids,
        ),
        isEmpty,
      );
    });
    test('Selbsttest: generatedViewIds liest beide Mengen', () {
      expect(
        generatedViewIds(
          "const Set<String> customViewIds = {'a', 'b'};\nconst Set<String> symbolPainterIds = {'c'};",
        ),
        {'a', 'b', 'c'},
      );
    });
  });

  group('ARCH-035 App-Tool-Ordner passen zu den Kern-Tools', () {
    test('Prototyp: Ordner, Body und Einstiegsfunktion stimmen', () {
      final paths = [
        for (final f in sources.keys)
          if (f.startsWith('gcw_app/lib/tools/'))
            f.substring('gcw_app/lib/tools/'.length),
      ];
      final files = parseAppToolFiles(paths);
      expect(files, isNotEmpty, reason: 'Scanner sieht App-Tool-Ordner');
      final problems = appToolProblems(
        files,
        readApp: (p) => sources['gcw_app/lib/tools/$p']!,
        // Symboltabellen haben keine eigene Definition, nur Daten.
        readDefinition: (c, i) =>
            c == 'symbol_tables' &&
                Directory('${packages.path}/gcw_core/lib/tools/$c/$i/assets')
                    .existsSync()
            ? 'SymbolTableBody('
            : sources['gcw_core/lib/tools/$c/$i/definition.dart'],
      );
      expectNoViolations([
        for (final p in problems) Violation('ARCH-035', 'gcw_app/lib/tools', p),
      ]);
    });
  });

  group('ARCH-031 Ausnahmen', () {
    test('Ausnahmeliste ist gepflegt: jede mit Regel, Datei, Datum, Grund', () {
      for (final e in archExceptions) {
        expect(e.rule, matches(RegExp(r'^ARCH-\d{3}$')));
        expect(e.date, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
        expect(e.reason.trim(), isNotEmpty);
        expect(
          sources.containsKey(e.file) ||
              File('${packages.path}/${e.file}').existsSync(),
          isTrue,
          reason: e.file,
        );
      }
    });
    test('jede Ausnahme nimmt noch etwas aus, sonst entfernen', () {
      // Alle Regeln zusammen: Eine einzelne kennt die Ausnahmen der anderen
      // nicht. Braucht eine weitere Regel eine Ausnahme, kommt sie hier dazu.
      final found = [
        ...scan(importBoundaryViolations),
        ...scan(crossToolViolations),
        ...scan(centralDependencyViolations),
        ...scan(forbiddenApiViolations),
        ...scan(viewImportViolations),
      ];
      expect(applyExceptions(found, archExceptions).stale, isEmpty);
    });
    test(
      'Selbsttest: Ausnahme nimmt aus; unbenutzte Ausnahme ist veraltet',
      () {
        const v = Violation('ARCH-017', 'gcw_core/lib/a.dart', 'x');
        const used = ArchException(
          'ARCH-017',
          'gcw_core/lib/a.dart',
          '2026-12-08',
          'Test',
        );
        const unused = ArchException(
          'ARCH-017',
          'gcw_core/lib/b.dart',
          '2026-12-08',
          'Test',
        );
        final result = applyExceptions([v], [used, unused]);
        expect(result.open, isEmpty);
        expect(result.stale, [unused]);
        expect(applyExceptions([v], const []).open, [v]);
      },
    );
  });
}
