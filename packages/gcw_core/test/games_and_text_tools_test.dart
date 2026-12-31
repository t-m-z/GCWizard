// Bowling, Catan, Türme von Hanoi, Würfelnetze, Scrabble-Übersicht, Wörtersuche,
// Sortieren und reguläre Ausdrücke. Erwartete Werte aus der alten App.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/games/word_search/logic/word_grid.dart';
import 'package:gcw_core/tools/science/regex/logic/effort.dart';
import 'package:gcw_core/tools/science/regex/logic/problems.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<List<ToolOutput>> sections(
    String id,
    Map<String, Object?> values,
  ) async => [
    for (final section
        in ((await runOk(id, values)) as SectionsOutput).sections)
      section.output,
  ];

  group('bowling', () {
    Future<String> total(String rolls, [int handicap = 0]) async =>
        (await sections('bowling', {
          'rolls': rolls,
          'handicap': handicap,
        })).first.copy!;

    test('Beispiele der alten App', () async {
      expect(await total('0 0'), '0');
      expect(await total('0 0', 30), '30');
      expect(await total('X X X X X X X X X X X X'), '300');
      expect(await total('10 5 5 10 7 1 8 2 10 10 10 6 4 9 1 10'), '201');
    });

    test('Schreibweisen', () async {
      expect(await total('X5/X718/XXX6/9/X'), '201');
      expect(await total('x | 5/ | x | 71 | 8/ | x | x | x | 6/ | 9/x'), '201');
    });

    test('Tabelle eines unvollständigen Spiels, mit Handicap', () async {
      final table =
          (await sections('bowling', {'rolls': 'X 7/ 9- 3', 'handicap': 5}))[1]
              as TableOutput;
      expect(table.rows, [
        ['1', 'X', '20', '25'],
        ['2', '7 /', '19', '44'],
        ['3', '9 -', '9', '53'],
        ['4', '3', '3', '56'],
      ]);
    });

    test('zehnter Frame', () async {
      Future<String> last(String rolls) async =>
          ((await sections('bowling', {
                    'rolls': '${'-- ' * 9}$rolls',
                    'handicap': 0,
                  }))[1]
                  as TableOutput)
              .rows
              .last[1];
      expect(await last('X3/'), 'X 3 /');
      expect(await last('X-/'), 'X - /');
      expect(await last('-/X'), '- / X');
      expect(await last('5/5'), '5 / 5');
      expect(await last('XXX'), 'X X X');
      expect(await last('XX-'), 'X X -');
    });

    test('Fehler', () async {
      Future<String> code(String rolls) async =>
          (await runErr('bowling', {'rolls': rolls, 'handicap': 0})).code;
      expect(await code('7 4'), 'error_bowling_pins');
      expect(await code('${'-- ' * 9}X74'), 'error_bowling_pins');
      expect(await code('/'), 'error_bowling_spare');
      expect(await code('X/'), 'error_bowling_spare');
      expect(await code('A'), 'error_bowling_char');
      expect(await code('-- ' * 11), 'error_bowling_length');
    });
  });

  test('catan', () async {
    Future<String> tokens(String input, String game) async =>
        (await runOk('catan', {'input': input, 'game': game})).copy!;
    expect(await tokens('Abc r Z', 'base'), '5 2 6 11');
    expect(await tokens('aZaZbzczdy', 'expansion'), '2 3 2 6 6 12');
  });

  group('tower_of_hanoi', () {
    test('drei Scheiben', () async {
      final [count, moves] = await sections('tower_of_hanoi', {'discs': 3});
      expect(count.copy, '7');
      final rows = (moves as TableOutput).rows;
      expect(rows, hasLength(7));
      expect(rows.first, ['1', '1: 1 → 3', '32 | – | 1']);
      expect(rows.last, ['7', '1: 1 → 3', '– | – | 321']);
    });

    test('viele Scheiben: nur die Anzahl', () async {
      final output = await sections('tower_of_hanoi', {'discs': 100});
      expect(output.single.copy, '1267650600228229401496703205375');
    });
  });

  test('dicenets: Gegenseiten ergeben sieben', () async {
    for (final (die, column) in [('right', '3 5 4'), ('left', '4 5 3')]) {
      final output = await runOk('dicenets', {'die': die}) as SceneOutput;
      final numbers = {
        for (final shape in output.scenes.single.shapes)
          if (shape is PainterText)
            (shape.x.floor(), shape.y.floor()): shape.text,
      };
      expect(numbers, hasLength(6));
      expect([for (var y = 0; y < 3; y++) numbers[(1, y)]].join(' '), column);
      expect([for (var x = 0; x < 4; x++) numbers[(x, 1)]].join(), '6512');
    }
  });

  test('scrabbleoverview', () async {
    final table =
        await runOk('scrabbleoverview', {'version': 'de'}) as TableOutput;
    expect(table.rows, contains(equals(['␣', '0', '2'])));
    expect(table.rows, contains(equals(['E', '1', '15'])));
  });

  group('word_search', () {
    const grid =
        'SSUNEZNALG\nSTNESIWBSÜ\nUTEBLOWEGT\nCCIERFGEII\nHÖHLENEREG\n'
        'EHENLFWENK\nHGNUREDNAW\nIAVOGELKSN';

    Map<String, Object?> values(
      String grid,
      String words, {
      Set<String> directions = const {
        'horizontal',
        'vertical',
        'diagonal',
        'reverse',
      },
      String gaps = 'keep',
    }) => {
      'grid': grid,
      'words': words,
      for (final direction in ['horizontal', 'vertical', 'diagonal', 'reverse'])
        direction: directions.contains(direction),
      'gaps': gaps,
    };

    Future<String> rest(Map<String, Object?> values) async =>
        (await sections('word_search', values)).last.copy!;

    test('waagerecht und rückwärts', () async {
      const words = 'Ast Vogel Höhlen Wander utu ean hite';
      final forward = await rest(
        values(grid, words, directions: {'horizontal'}),
      );
      expect(forward.split('\n')[4], '······EREG');
      expect(forward.split('\n')[6], 'HGNUREDNAW');
      final both = await rest(
        values(grid, words, directions: {'horizontal', 'reverse'}),
      );
      expect(both.split('\n')[6], 'HGNU······');
      expect(both.split('\n')[7], 'IA·····KSN');
    });

    test('senkrecht und beide Diagonalen', () async {
      expect(await rest(values('axx\nbxx\ncxx', 'abc')), '·xx\n·xx\n·xx');
      expect(await rest(values('axx\nxbx\nxxc', 'abc')), '·xx\nx·x\nxx·');
      expect(await rest(values('xxa\nxbx\ncxx', 'abc')), 'xx·\nx·x\n·xx');
      expect(
        await rest(values('xxa\nxbx\ncxx', 'cba', directions: {'diagonal'})),
        'xxa\nxbx\ncxx',
      );
    });

    test('Wörter dürfen sich überlappen', () async {
      expect(await rest(values('ABCDEX', 'abc cde')), '·····X');
      expect(await rest(values('HAUSTUERX', 'haus haustuer')), '········X');
      expect(await rest(values('ANANAX', 'ana')), '·····X');
    });

    test('Sonderzeichen, ß und Platzhalter', () async {
      expect(await rest(values('GROß\nGROSSX', 'groß')), '······\n·····X');
      expect(await rest(values('A(BC', '(b')), 'A··C');
      expect(await rest(values('SONNEX', 's.nn')), '····EX');
    });

    test('Lücken auffüllen', () async {
      const small = 'abc\nxyz\nde';
      expect(await rest(values(small, 'xyz')), 'abc\n···\nde·');
      expect(await rest(values(small, 'xyz', gaps: 'down')), '···\nab·\ndec');
      expect(await rest(values(small, 'xyz', gaps: 'up')), 'abc\nde·\n···');
      expect(await rest(values(small, 'by', gaps: 'left')), 'ac·\nxz·\nde·');
      expect(await rest(values(small, 'by', gaps: 'right')), '·ac\n·xz\n·de');
    });

    test('der Rest lässt sich wieder als Gitter einfügen', () {
      final parsed = WordGrid.parse('a·c\n···\n\u00a0 b c');
      expect('$parsed', 'a·c\n···\n·bc');
      expect('${WordGrid.parse('$parsed')}', '$parsed');
    });

    test('gefundene Buchstaben sind farbig hinterlegt', () async {
      final scene =
          ((await sections('word_search', values('abc', 'ab'))).first
                  as SceneOutput)
              .scenes
              .single;
      expect(scene.shapes.whereType<PainterText>(), hasLength(3));
      expect(scene.shapes.whereType<PainterPolygon>(), hasLength(3));
    });
  });

  group('sort', () {
    Future<String> sort(
      String input,
      String type, {
      bool descending = false,
      bool caseSensitive = true,
    }) async => (await runOk('sort', {
      'input': input,
      'type': type,
      'case_sensitive': caseSensitive,
      'descending': descending,
      'details': false,
    })).copy!;

    test('Arten', () async {
      expect(await sort('cba 1B', 'characters'), ' 1Babc');
      expect(await sort('b a\nC ', 'words'), 'C a b');
      expect(await sort('b a\r\nC\n\nA', 'lines'), 'A\nC\nb a');
      expect(await sort('dcb  hgf\nca', 'characters_in_words'), 'bcd  fgh\nac');
    });

    test('absteigend, ohne Groß- und Kleinschreibung, Emoji', () async {
      expect(await sort('abC', 'characters', descending: true), 'baC');
      expect(await sort('bCa', 'characters', caseSensitive: false), 'ABC');
      expect(await sort('b😀a', 'characters'), 'ab😀');
    });

    test('nummerierte Liste', () async {
      final [_, list] = await sections('sort', {
        'input': 'b a',
        'type': 'words',
        'case_sensitive': true,
        'descending': false,
        'details': true,
      });
      expect((list as TableOutput).rows, [
        ['1', 'a'],
        ['2', 'b'],
      ]);
    });
  });

  group('regex', () {
    Map<String, Object?> values(
      String input,
      String pattern, {
      bool dotAll = false,
      bool caseSensitive = true,
    }) => {
      'input': input,
      'pattern': pattern,
      'multi_line': true,
      'case_sensitive': caseSensitive,
      'unicode': false,
      'dot_all': dotAll,
    };

    test('Treffer und Gruppen', () async {
      final [result, marked, matches] = await sections(
        'regex',
        values(
          'susi wacht einsam wenn ulla schläft',
          '(eins|zwei|drei|vier|fuenf|sechs|sieben|acht|neun|null)',
        ),
      );
      expect(result.copy, 'achteins');
      expect((matches as TableOutput).rows, [
        ['7', 'acht', 'acht'],
        ['12', 'eins', 'eins'],
      ]);
      expect((marked as TextOutput).marks, [
        (start: 6, end: 10),
        (start: 11, end: 15),
      ]);
    });

    test('Stellen im Text', () async {
      // Ein Treffer ohne Zeichen hat keine Stelle.
      final empty = await sections('regex', values('ab', r'^'));
      expect(empty, hasLength(2));
      // Der Punkt trifft jede Hälfte des Emojis einzeln.
      final emoji = await sections('regex', values('a😀b', '.'));
      expect((emoji[1] as TextOutput).marks, [
        (start: 0, end: 1),
        (start: 1, end: 3),
        (start: 3, end: 4),
      ]);
    });

    test('Schalter', () async {
      Future<String> result(Map<String, Object?> values) async =>
          (await sections('regex', values)).first.copy!;
      expect(await result(values('a\nb', 'a.b', dotAll: true)), 'a\nb');
      expect(await result(values('aA', 'a', caseSensitive: false)), 'aA');
      expect((await runOk('regex', values('hallo', ''))).copy, 'hallo');
    });

    test('Fehler', () async {
      expect(
        (await runErr('regex', values('a', '('))).code,
        'error_regex_open_group',
      );
      expect(
        regexProblem(
          'Illegal RegExp pattern (SyntaxError: Invalid regular expression: '
              '/Invalid group(/: Unterminated group)',
          'Invalid group(',
        ),
        'error_regex_open_group',
      );
      expect(regexProblem('missing )', '(a'), isNull);
      expect(
        (await runErr('regex', values('a\nb', 'a.b'))).code,
        'error_regex_no_match',
      );
    });
  });

  test('Zu aufwendige Ausdrücke enden mit einer Meldung', () async {
    for (final pattern in [r'(a+)+$', r'(a|a)*c', '(?=(a+)+b)x', '(.*)*c']) {
      expect(
        (await runErr('regex', {
          'input': '${'a' * 60}!',
          'pattern': pattern,
        })).code,
        'error_regex_too_slow',
        reason: pattern,
      );
    }
    // Langer Text mit gewöhnlichem Ausdruck.
    final numbers = await runOk('regex', {
      'input': 'N 52° 31.2 ' * 5000,
      'pattern': r'(\d+)\s*°',
    });
    expect((numbers as SectionsOutput).sections.first.output.copy, '52' * 5000);
  });

  test(
    'Der Aufwand wird wie von RegExp gezählt, auch bei Sonderformen',
    () async {
      Future<bool> feasible(
        String pattern,
        String text, {
        bool unicode = false,
      }) => isRegexFeasible(
        RegExp(pattern, unicode: unicode),
        text,
        pause: () async {},
        limit: 100000,
      );
      // Jeder dieser Ausdrücke passt sofort; läse die Prüfung ihn falsch, liefe
      // sie in die Wiederholung am Ende.
      const slow = r'|(z+)+$';
      for (final (pattern, unicode) in [
        (r'(?<n>z)\k<n>+z*!', false),
        (r'(z)\1{2,}z*?!', false),
        (r'(?<=^)z+(?!z)!', false),
        (r'(?<!z)[^a\]]+(?<=z!)', false),
        (r'\p{L}+\u{21}', true),
        (r'\bz{1,}\B|z+\b!', false),
        (r'\x7a+?\041', false),
      ]) {
        expect(
          await feasible('(?:$pattern)$slow', '${'z' * 40}!', unicode: unicode),
          isTrue,
          reason: pattern,
        );
      }
      expect(await feasible(slow.substring(1), '${'z' * 40}!'), isFalse);
    },
  );

  test('PainterText auf dem Kopf und nie antippbar', () {
    const scene = PainterScene(4, 2, [PainterText(1, 0.5, 'a', size: 1)]);
    final turned = scene.upsideDown().shapes.single as PainterText;
    expect((turned.x, turned.y, turned.turned), (3, 1.5, true));
    expect(scene.hitTest(1, 0.5), isNull);
  });
}
