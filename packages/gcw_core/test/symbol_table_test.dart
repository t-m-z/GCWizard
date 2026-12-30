// Symboltabellen-Logik (ADR-0047 Nr. 6) und Aktionen zu Ergebnissen (NAV-023).
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

const _de = SymbolEntry('DE', 'Germany');
const _fr = SymbolEntry('FR', 'France');
const _at = SymbolEntry('AT', 'Austria');

/// Nach Namen sortiert; je zwei Buchstaben sind ein Code.
final _hooks = SymbolTableHooks(
  sortHook: (entries) => [...entries]..sort((a, b) => a.name.compareTo(b.name)),
  encodeHook: (text, table) => [
    for (final pair in RegExp('[a-z]{2}').allMatches(text))
      ...table.where((e) => e.code == pair[0]!.toUpperCase()),
  ],
);

void main() {
  test('parseSymbolTable: kaputte Einträge fehlen, kaputtes JSON wirft', () {
    final table = parseSymbolTable('[{"code":"A","name":"a"},{"code":1}]');
    expect(table.map((e) => e.code), ['A']);
    expect(() => parseSymbolTable('{kaputt'), throwsFormatException);
    expect(() => parseSymbolTable('{}'), throwsFormatException);
  });

  test(
    'Bild-Referenz (BODY-013): nur relative Asset-Pfade, sonst kein Bild',
    () {
      SymbolEntry? parse(Object? image) =>
          SymbolEntry.fromJson({'code': 'A', 'name': 'a', 'image': image});
      expect(parse('img/a.png')?.image, 'img/a.png');
      expect(parse(null)?.image, isNull);
      expect(parse(5)?.image, isNull);
      for (final bad in [
        '',
        '/etc/a.png',
        r'\a.png',
        '../a.png',
        'img/../a.png',
        'img//a.png',
        'https://x.test/a.png',
        r'img\a.png',
      ]) {
        expect(parse(bad)?.image, isNull, reason: bad);
        expect(isRelativeAssetPath(bad), isFalse, reason: bad);
      }
      // Eintrag ohne Bild bleibt gültig; der Kern liefert nur den Pfad.
      expect(const SymbolEntry('A', 'a').image, isNull);
    },
  );

  test('Standard: sortiert nach Code, encodiert Zeichen für Zeichen', () {
    const entries = [_fr, _de, _at];
    expect(sortSymbols(entries, const {}).map((e) => e.code), [
      'AT',
      'DE',
      'FR',
    ]);
    const letters = [SymbolEntry('a', 'A'), SymbolEntry('b', 'B')];
    expect(encodeSymbols('aXB', letters, const {}).map((e) => e.code), [
      'a',
      'b',
    ]);
    // `case_sensitive` und `ignore` aus der Konfiguration.
    expect(
      encodeSymbols('aB', letters, const {
        'case_sensitive': true,
      }).map((e) => e.code),
      ['a'],
    );
    expect(
      encodeSymbols('a-b', letters, const {'ignore': '-'}).map((e) => e.code),
      ['a', 'b'],
    );
  });

  test('Haken ersetzen die Standardlogik', () {
    const entries = [_fr, _de, _at];
    expect(
      sortSymbols(entries, const {}, hooks: _hooks).map((e) => e.code),
      ['AT', 'FR', 'DE'], // Austria, France, Germany
    );
    expect(
      encodeSymbols(
        'de fr?x',
        entries,
        const {},
        hooks: _hooks,
      ).map((e) => e.code),
      ['DE', 'FR'],
    );
    expect(encodeSymbols('D', entries, const {}, hooks: _hooks), isEmpty);
  });

  test(
    'CustomBody: Art und Felder in der Definition, Felder bleiben Standard',
    () {
      final colors = toolEntries.firstWhere((e) => e.id == 'colors').definition;
      final wherigo = toolEntries
          .firstWhere((e) => e.id == 'wherigo')
          .definition;
      expect((colors.body as CustomBody).kind, CustomKind.input);
      expect((wherigo.body as CustomBody).kind, CustomKind.output);
      expect(colors.acceptedKeys, {'space', 'value'});
    },
  );

  test('openActionsFor: Aktion nur mit gültigen Werten und erlaubtem Ziel', () {
    final entry = toolEntries.firstWhere((e) => e.id == 'alphabet_values');
    const output = TextOutput('8 1 12 = 21');
    expect(
      entry.openActionsFor(
        {'input': 'HAL', 'alphabet': 'az'},
        output,
        catalogs: catalogs,
      ),
      [
        const OpenToolAction('rotation_rot13', {'input': 'HAL'}),
      ],
    );
    // Ungültige Werte: keine Aktion, kein Fehler.
    expect(
      entry.openActionsFor({'alphabet': 'az'}, output, catalogs: catalogs),
      isEmpty,
    );
    // Tool ohne Aktionen.
    final rot = toolEntries.firstWhere((e) => e.id == 'rotation_rot13');
    expect(rot.openActionsFor({'input': 'a'}, output), isEmpty);
  });
}
