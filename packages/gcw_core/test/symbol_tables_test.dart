// Alle Symboltabellen in tools/symbol_tables/ (TEST-011, TOOL-019, TOOL-037)
// und der Teil des Generators, der sie einsammelt. Eine neue Tabelle braucht
// nur eine Zeile in `symbol_tables_expected.json`.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import '../tool/gen.dart';

final _root = Directory('lib').existsSync() ? '.' : 'gcw_core';

final class _Files implements AssetSource {
  const _Files();

  @override
  Future<String> loadString(String path) => File('$_root/$path').readAsString();

  @override
  Future<Uint8List> loadBytes(String path) =>
      File('$_root/$path').readAsBytes();
}

Future<SymbolTable> _load(String key) async {
  final entry = await loadTool('symboltables_$key');
  return SymbolTable.load(
    entry.definition.body as SymbolTableBody,
    const _Files(),
    tableKey: key,
    text: (key) => englishTexts[key]!,
    hooks: (entry.tool as HasSymbolHooks).symbolHooks,
  );
}

void main() {
  for (final definition in symbolTableDefinitions) {
    final key = definition.id.substring(symbolTablePrefix.length);
    test(
      '$key: lädt, jedes Bild ist ein PNG, config.file ist aktuell',
      () async {
        final table = await _load(key);
        expect(table.entries, hasLength(greaterThan(1)));
        for (final entry in table.entries) {
          expect(entry.code, isNotEmpty, reason: entry.name);
          expect(table.images[entry.image]!.sublist(1, 4), utf8.encode('PNG'));
        }
        final config = File(
          '$_root/lib/tools/symbol_tables/$key/assets/config.file',
        );
        expect(
          (definition.body as SymbolTableBody).config,
          config.existsSync() ? jsonDecode(config.readAsStringSync()) : isEmpty,
          reason: 'Generator ausführen: dart run tool/gen.dart',
        );
      },
    );
  }

  // Anzahl, erstes und letztes Symbol je Tabelle (TEST-011), aus der alten App
  // ausgelesen. Eine neue Tabelle braucht hier eine Zeile.
  test('Anzahl und Pflichtsymbole', () async {
    final expected = jsonDecode(
      File('$_root/test/symbol_tables_expected.json').readAsStringSync(),
    );
    final actual = <String, Object>{};
    for (final definition in symbolTableDefinitions) {
      final key = definition.id.substring(symbolTablePrefix.length);
      final codes = [for (final e in (await _load(key)).entries) e.code];
      actual[key] = [codes.length, codes.first, codes.last];
    }
    expect(actual, expected);
  });

  test('Sonderreihenfolge aus hooks.dart', () async {
    final rests = await _load('notes_restvalues');
    expect(rests.entries.take(4).map((e) => e.code), ['8', '4', '2', '1']);
  });

  test('das Tool gibt den Text zurück; der Server kennt es nicht', () async {
    final entry = await loadTool('symboltables_zamonian');
    final events = await entry.runValues({
      'input': '10',
    }, RunContext()).toList();
    expect((events.last as RunDone).output.display, '10');
    expect(entry.definition.server, ServerExposure.omitted);
    expect(
      resolveTool(
        toolDefinitions,
        'SymbolTable_symboltables_zamonian',
      )!.tool.id,
      'symboltables_zamonian',
    );
  });

  test('Generator: vollständiger Ordner, sonst eine klare Meldung', () {
    const texts = {'symboltables_x.title', 'symboltables_x.keywords'};
    expect(
      symbolTableProblems('x', {
        'assets/x.zip',
        'assets/x_encryption.zip',
        'assets/logo.png',
      }, texts: texts),
      isEmpty,
    );
    final problems = symbolTableProblems('x', {
      'assets/a.zip',
      'assets/b.zip',
      'run.dart',
    }, texts: const {}).join('\n');
    expect(problems, contains('gefunden 2'));
    expect(problems, contains('logo.png fehlt'));
    expect(problems, contains('symboltables_x.title fehlt'));
    expect(problems, contains('run.dart gehört nicht hierher'));
  });

  test('Generator: Eintrag mit Haken und Sonderzeichen', () {
    final source = renderSymbolTables([
      (
        key: 'x',
        archive: 'x.zip',
        hasHooks: true,
        hasLicenses: true,
        described: true,
        hasExample: false,
        config: {
          'special_mappings': {'a': r'$'},
        },
      ),
    ]);
    expect(
      source,
      contains("'tools/symbol_tables/x/hooks.dart' deferred as h0"),
    );
    expect(source, contains(r'{"a":"\$"}'));
    expect(source, contains('h0.symbolTableHooks'));
    expect(source, contains('licenses: l0.symbolTableLicenses'));
    expect(source, contains('described: true'));
    expect(source, isNot(contains('hasExample')));
  });
}
