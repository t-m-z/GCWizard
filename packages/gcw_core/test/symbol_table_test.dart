// Symboltabellen-Logik (ADR-0047 Nr. 6) und Aktionen zu Ergebnissen (NAV-023).
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/symbols/flag_lookup/hooks.dart';
import 'package:test/test.dart';

const _de = SymbolEntry('DE', 'Germany');
const _fr = SymbolEntry('FR', 'France');
const _at = SymbolEntry('AT', 'Austria');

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
      sortSymbols(entries, const {}, hooks: flagHooks).map((e) => e.code),
      ['AT', 'FR', 'DE'], // Austria, France, Germany
    );
    expect(
      encodeSymbols(
        'de fr?x',
        entries,
        const {},
        hooks: flagHooks,
      ).map((e) => e.code),
      ['DE', 'FR'],
    );
    expect(encodeSymbols('D', entries, const {}, hooks: flagHooks), isEmpty);
  });

  test(
    'flag_lookup: SymbolTableBody, Felder bleiben Standard (Server/Tab)',
    () {
      final entry = toolEntries.firstWhere((e) => e.id == 'flag_lookup');
      expect(entry.definition.body, isA<SymbolTableBody>());
      expect(entry.definition.acceptedKeys, {'code'});
      expect(entry.tool, isA<HasSymbolHooks>());
    },
  );

  test(
    'CustomBody: Art und Felder in der Definition, Felder bleiben Standard',
    () {
      final divide = toolEntries.firstWhere((e) => e.id == 'divide').definition;
      final counter = toolEntries
          .firstWhere((e) => e.id == 'slow_counter')
          .definition;
      expect((divide.body as CustomBody).kind, CustomKind.input);
      expect((counter.body as CustomBody).kind, CustomKind.output);
      expect(divide.acceptedKeys, {'numerator', 'denominator'});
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
