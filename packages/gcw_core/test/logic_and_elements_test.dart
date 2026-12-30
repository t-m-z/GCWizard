/// Logikrätsel-Helfer, Tafeln der Elemente und die alten IDs der Länderflaggen.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:gcw_core/domain/periodic_table/elements_of_geocaching.dart';
import 'package:gcw_core/domain/periodic_table/periodic_table.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/games/logicalsupporter/logic/logic_puzzle.dart';
import 'package:gcw_core/tools/games/logicalsupporter/logic/relation.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<BoardInput> _board(String id, Map<String, Object?> values) async =>
    ((await loadTool(id)).tool as HasBoardInput).boardInput(values);

bool? _together(LogicPuzzle puzzle, String p, String q) {
  Item item(String code) => (
    category: code.codeUnitAt(0) - 65,
    item: int.parse(code.substring(1)) - 1,
  );
  return puzzle.together(item(p), item(q));
}

LogicPuzzle _puzzle(int categories, int items, String relations) =>
    LogicPuzzle(categories, items, readRelations(relations).relations);

void main() {
  group('Logikrätsel', () {
    test('Regeln', () {
      final one = _puzzle(3, 3, 'A1+B2');
      expect(_together(one, 'A1', 'B1'), isFalse);
      expect(_together(one, 'A3', 'B2'), isFalse);
      expect(_together(one, 'A2', 'B1'), isNull);
      // Nur eines bleibt übrig.
      expect(_together(_puzzle(2, 3, 'A1-B1, A1-B3'), 'A1', 'B2'), isTrue);
      // Was zusammengehört, teilt alle Beziehungen.
      final shared = _puzzle(3, 3, 'A1+B2, B2+C3, A2-C1');
      expect(_together(shared, 'A1', 'C3'), isTrue);
      expect(_together(shared, 'A2', 'C2'), isTrue);
      expect(_together(shared, 'A3', 'C1'), isTrue);
    });

    test('Widerspruch: die frühere Angabe gilt', () {
      final puzzle = _puzzle(3, 2, 'A1+B1, B1+C1, A1-C1, A2+B2');
      expect(relationText(puzzle.contradiction!), 'A1-C1');
      expect(relationsText(puzzle.given), 'A1+B1, B1+C1, A2+B2');
    });

    test('Schreibweisen und Fehler', () {
      expect(
        relationsText(readRelations(' b2 + a1;A3 – C1\nd1−a2').relations),
        'A1+B2, A3-C1, A2-D1',
      );
      expect(readRelations('A1+A2, A0-B1, foo, A1+B1').unknown, [
        'A1+A2',
        'A0-B1',
        'FOO',
      ]);
    });

    test('Beispiel der alten App', () async {
      final output = await runOk('logicalsupporter', {
        'relations':
            'A1+B3, B3+C1, C1+D3, A2+B1, A2+C2, A3+B2, A3+D4, '
            'A4+B5, A4+C4, A5+D1, B4+C5, A2+D2, A3+C3',
      }) as SectionsOutput;
      expect(output.sections.first.output.display.split('\n'), [
        'Steffi · Graf · 1969 · D',
        'George · Cambridge · 2013 · UK',
        'Barack · Obama · 1961 · USA',
        'Carla · Bruni · 1967 · F',
        'Roger · Federer · 1981 · CH',
      ]);
    });

    test('Datei der alten App, auch mit Nummern über 9', () async {
      final json = {
        'items': [
          ['x'],
        ],
        'n': ['b2a0', 'b11c10'],
        'nc': 3,
        'ni': 12,
        'p': ['b0a11'],
      };
      final file = FileValue(
        'logical.json',
        Uint8List.fromList(utf8.encode(jsonEncode(json))),
      );
      final output =
          await runOk('logicalsupporter', {'file': file}) as SectionsOutput;
      String text(String key) => output.sections
          .firstWhere((s) => s.labelKey == 'logicalsupporter.$key')
          .output
          .copy!;
      expect(text('relations'), 'A12+B1, A1-B3, B12-C11');
      expect(text('names'), startsWith('x, A2, A3'));
      final saved = output.sections.last.output as BinaryOutput;
      final back = jsonDecode(utf8.decode(saved.bytes)) as Map;
      for (final key in ['n', 'nc', 'ni', 'p']) {
        expect(back[key], json[key]);
      }
    });

    test('Fehler', () async {
      Future<String> code(Map<String, Object?> values) async =>
          (await runErr('logicalsupporter', values)).code;
      expect(await code({'relations': 'A1*B2'}), 'error_logic_relation');
      expect(
        await code({'relations': 'A1+B1, A1+B2'}),
        'error_logic_contradiction',
      );
      for (final text in [
        'x',
        '[]',
        '{"nc":3}',
        '{"nc":26,"ni":5}',
        '{"nc":3,"ni":3,"p":["b0"]}',
        '{"nc":3,"ni":3,"p":5}',
      ]) {
        final file = FileValue('a.json', Uint8List.fromList(utf8.encode(text)));
        expect(await code({'file': file}), 'error_logic_file', reason: text);
      }
    });

    test('Antippen', () async {
      final board = await _board('logicalsupporter', {
        'categories': 3,
        'items': 3,
      });
      expect(board.cells, hasLength(27));
      final tap = board.toggled!;
      expect(tap('', 'A1 B2'), 'A1-B2');
      expect(tap('A1-B2', 'A1 B2'), 'A1+B2');
      expect(tap('A1+B2', 'A1 B2'), '');
      // Eine Folgerung wird zur eigenen Angabe.
      expect(tap('A1+B2', 'A1 B1'), 'A1+B2, A1-B1');
      // Ein Plus ergäbe hier einen Widerspruch.
      expect(tap('A1+B2, A1-B1', 'A1 B1'), 'A1+B2');
      final scene = board.scene(board.read(''));
      expect(
        scene.shapes.map((shape) => shape.id).nonNulls.toSet(),
        board.cells.toSet(),
      );
    });

    test('Größe: Angaben außerhalb fallen weg', () {
      expect(
        relationsText(_puzzle(2, 2, 'A1+C1, A3+B1, A1+B1').given),
        'A1+B1',
      );
      final large = _puzzle(10, 15, 'A1+B1, B1+J15, J15-C3');
      expect(_together(large, 'A1', 'C3'), isFalse);
    });
  });

  group('Tafeln der Elemente', () {
    for (final (id, count, width) in [
      ('periodictable', periodicElements.length, 19),
      ('elementsofgeocaching', geocachingElements.length, 10),
    ]) {
      test('$id: jedes Element hat einen eigenen Platz', () async {
        final board = await _board(id, const {});
        expect(board.cells, hasLength(count));
        final scene = board.scene(board.read(''));
        final corners = {
          for (final shape in scene.shapes)
            if (shape.id != null) (shape as PainterPolygon).points.first,
        };
        expect(corners, hasLength(count));
        for (final (x, y) in corners) {
          expect(scene.hitTest(x + 0.5, y + 0.5), isNotNull);
          expect(x, inInclusiveRange(1, width - 1));
        }
        expect(board.toggled!('H', board.cells.last), board.cells.last);
      });
    }

    test('zeigt dieselben Daten wie das Tool mit den Listen', () async {
      for (final text in ['Fe', 'fe', '26']) {
        final output = await runOk('periodictable', {'element': text});
        expect(
          output.copy,
          (await runOk('periodictable_dataview', {'element': 'fe'})).copy,
        );
      }
      expect(
        (await runOk('elementsofgeocaching', {'element': '2'})).copy,
        (await runOk('elementsofgeocaching_dataview', {'element': 'gc'})).copy,
      );
      expect(
        (await runErr('periodictable', {'element': 'Xx'})).code,
        'error_element_unknown',
      );
    });
  });

  test('Länderflaggen: die alten IDs führen zur Symboltabelle', () {
    final table = toolDefinitions.firstWhere(
      (d) => d.id == 'symboltables_country_flags',
    );
    expect(
      table.aliases.map((alias) => alias.id),
      containsAll(['countries_flags', 'CountriesFlags_countries_flags']),
    );
  });
}
