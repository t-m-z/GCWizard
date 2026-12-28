// Symboltabelle aus Bilddateien: Bild-ZIP, config.file, Reihenfolge und Suche
// (ADR-0025, BODY-009/010, TEST-011).
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/symbol_tables/_common/sorts.dart';
import 'package:test/test.dart';

Uint8List _zip(Map<String, List<int>> files) {
  final archive = Archive();
  files.forEach((name, data) => archive.add(ArchiveFile.bytes(name, data)));
  return ZipEncoder().encodeBytes(archive);
}

List<SymbolEntry> _table(
  List<String> files, {
  Map<String, Object?> config = const {},
  SymbolSortHook? sortHook,
}) => buildSymbolTable(
  tableKey: 'demo',
  files: files,
  config: SymbolTableConfig.fromMap(config),
  text: (key) => '<$key>',
  sortHook: sortHook,
);

List<String> _codes(List<SymbolEntry> table) => [for (final e in table) e.code];

List<String?> _match(String text, List<String> files, {bool strict = false}) =>
    [
      for (final e in matchSymbols(
        text,
        _table(files, config: {'case_sensitive': strict}),
        caseSensitive: strict,
      ))
        e?.image,
    ];

void main() {
  group('Bild-ZIP', () {
    test('liefert Bilder in der Reihenfolge des ZIPs, sonst nichts', () {
      final images = readSymbolImages(
        _zip({
          'b.png': [1, 2],
          'quelle.txt': utf8.encode('Quelle'),
          'a.PNG': [3],
        }),
      );
      expect(images.keys, ['b.png', 'a.PNG']);
      expect(images['b.png'], [1, 2]);
    });

    test('ohne Bilder oder kaputt: FormatException', () {
      expect(
        () => readSymbolImages(_zip({'a.txt': utf8.encode('x')})),
        throwsFormatException,
      );
      expect(
        () => readSymbolImages(utf8.encode('kein ZIP')),
        throwsFormatException,
      );
    });
  });

  group('config.file', () {
    test('fehlende und falsch getippte Schlüssel gelten als nicht gesetzt', () {
      final config = SymbolTableConfig.parse(
        '{"case_sensitive": "ja", "ignore": "x", "translate": ["a", 1]}',
      );
      expect(config.caseSensitive, isFalse);
      expect(config.ignore, isEmpty);
      expect(config.translate, {'a'});
      expect(config.specialMappings, isEmpty);
    });

    test('kein JSON-Objekt: FormatException', () {
      expect(() => SymbolTableConfig.parse('[]'), throwsFormatException);
      expect(() => SymbolTableConfig.parse('{'), throwsFormatException);
    });
  });

  group('Code aus dem Dateinamen', () {
    test('groß geschrieben, ohne Randstriche, Zeichen mit festem Namen', () {
      final table = _table(['a.png', '_b_.png', 'ampersand.png', 'info.txt']);
      expect(_codes(table), ['&', 'A', 'B']);
      expect(table.last.name, '_b_');
      expect(table.last.image, '_b_.png');
    });

    test('case_sensitive und keep_case', () {
      expect(_codes(_table(['a.png'], config: {'case_sensitive': true})), [
        'a',
      ]);
      expect(
        _codes(
          _table(
            ['a.png', 'b.png'],
            config: const {
              'keep_case': ['b'],
            },
          ),
        ),
        ['A', 'b'],
      );
    });

    test('special_mappings, ignore, translate', () {
      final table = _table(
        ['x.png', 'logo.png', 'sun.png'],
        config: const {
          'case_sensitive': true,
          'special_mappings': {'x': 'SCH'},
          'ignore': ['logo'],
          'translate': ['sun'],
        },
      );
      expect(_codes(table), ['SCH', '<symboltables_demo_sun>']);
      expect(
        _codes(
          _table(
            ['sun.png'],
            config: const {
              'case_sensitive': true,
              'translate': ['sun'],
              'translation_prefix': 'color_',
            },
          ),
        ),
        ['<color_sun>'],
      );
    });
  });

  group('Reihenfolge', () {
    test('Zahlen nach Wert, dann Zeichen, dann übersetzte Wörter', () {
      expect(
        _codes(
          _table(
            ['b.png', 'a.png', '10.png', '9.png', 'z.png'],
            config: const {
              'translate': ['a'],
            },
          ),
        ),
        ['9', '10', 'B', 'Z', '<SYMBOLTABLES_DEMO_A>'],
      );
    });

    test('Notennamen: Vorzeichen vor Nummer', () {
      expect(
        _codes(
          _table([
            '1_k.png',
            '10.png',
            '2.png',
            '1_b.png',
          ], sortHook: sortNoteNames),
        ),
        ['2', '10', '1_B', '1_K'],
      );
    });

    test('Notenwerte: ohne Punkt zuerst, große Werte vorn', () {
      expect(
        _codes(
          _table(['1_2.png', '0_-1.png', '0_3.png'], sortHook: sortNoteValues),
        ),
        ['0_3', '0_-1', '1_2'],
      );
    });

    test('Verkehrszeichen: Nummer, Unternummer, Variante', () {
      expect(
        _codes(
          _table([
            '1000-10.png',
            '101-20.png',
            '274.1.png',
            '101-10.png',
            '274.png',
          ], sortHook: sortGermanTrafficSigns),
        ),
        ['101-10', '101-20', '274', '274.1', '1000-10'],
      );
    });
  });

  group('Text in Symbole', () {
    test('der längste Code gewinnt, Unbekanntes ist null', () {
      expect(_match('schas?', ['s.png', 'sch.png', 'a.png']), [
        'sch.png',
        'a.png',
        's.png',
        null,
      ]);
    });

    test('Groß- und Kleinschreibung zählt nur mit case_sensitive', () {
      expect(_match('aA', ['A.png']), ['A.png', 'A.png']);
      expect(_match('aA', ['A.png'], strict: true), [null, 'A.png']);
    });

    test('bei gleichem Code gilt das erste Symbol; leer bleibt leer', () {
      expect(_match('A', ['a.png', 'a_.png']), ['a.png']);
      expect(_match('', ['a.png']), isEmpty);
      expect(matchSymbols('ab', const [], caseSensitive: false), [null, null]);
    });
  });

  test('AssetSource.loadBytes: Daten oder Fehler', () async {
    final source = InMemoryAssetSource(const {}, {
      'a.zip': Uint8List.fromList([1]),
    });
    expect(await source.loadBytes('a.zip'), [1]);
    await expectLater(source.loadBytes('b.zip'), throwsStateError);
  });
}
