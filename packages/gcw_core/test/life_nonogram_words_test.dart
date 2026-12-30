import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/games/_common/cell_grid.dart';
import 'package:gcw_core/tools/games/gameoflife/logic/rle.dart';
import 'package:gcw_core/tools/games/gameoflife/logic/rules.dart';
import 'package:gcw_core/tools/games/gameoflife/run.dart';
import 'package:gcw_core/tools/games/nonogramsolver/logic/nonogram.dart';
import 'package:gcw_core/tools/games/verbal_arithmetic/logic/equation.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

String? _part(ToolOutput output, String key) =>
    ((output as SectionsOutput).sections
                .where((section) => section.labelKey == key)
                .firstOrNull
                ?.output
            as TextOutput?)
        ?.value;

void main() {
  group('Spiel des Lebens', () {
    Future<String?> life(
      String board, {
      int steps = 1,
      Map<String, Object?> more = const {},
    }) async => _part(
      await runOk('gameoflife', {
        'mode': 'decode',
        'board': board,
        'width': 5,
        'height': 5,
        'steps': steps,
        ...more,
      }),
      'board.text',
    );

    test('Blinker und Gleiter', () async {
      expect(
        await life('.....\n.....\n.###.'),
        '.....\n..#..\n..#..\n..#..\n.....',
      );
      expect(
        await life('bob\$2bo\$3o!', steps: 4),
        '.....\n..#..\n...#.\n.###.\n.....',
      );
    });

    test('runde Welt: der Gleiter kommt zurück', () async {
      expect(
        await life('bob\$2bo\$3o!', steps: 20, more: {'edge': 'round'}),
        '.#...\n..#..\n###..\n.....\n.....',
      );
    });

    test('Regeln aus der Datei, sonst die gewählten', () async {
      const pattern = 'x = 3, y = 1, rule = B1/S\nbo!';
      expect(await life(pattern), '#.#..\n###..\n.....\n.....\n.....');
      expect(
        await life(pattern, more: {'rules': 'conway'}),
        '.....\n.....\n.....\n.....\n.....',
      );
      expect(
        await life(
          '.#',
          more: {'rules': 'custom', 'survive': '', 'birth': '1'},
        ),
        '#.#..\n###..\n.....\n.....\n.....',
      );
    });

    test('Antiwelt: Rollen von lebend und tot vertauscht', () {
      expect('${LifeRules('23', '3').inverse}', 'B0123478/S01234678');
      expect('${rulesFor('inverse_copy', '', '')}', 'B02468/S02468');
    });

    test('RLE lesen und schreiben', () {
      const rle = 'x = 7, y = 4, rule = B3/S23\n2ob2obo\$o3b3o2\$bo!';
      final grid = readPattern('#C Bemerkung\n$rle')!.grid;
      expect(grid.text, '##.##.#\n#...###\n.......\n.#.....');
      expect(writeRle(grid, LifeRules('23', '3')), rle);
      expect('${readPattern('x=1,y=1,rule=23/36\no!')!.rules}', 'B36/S23');
      expect(readPattern('x = 9999, y = 1\no!'), isNull);
    });

    test('.cells mit Bemerkungen', () {
      expect(readPattern('!Name: Block\nOO\nOO')!.grid.text, '##\n##');
    });

    test('Datei statt Brett', () async {
      final output = await runOk('gameoflife', {
        'mode': 'decode',
        'file': FileValue('block.rle', utf8.encode('x = 2, y = 2\n2o\$2o!')),
        'board': '',
        'width': 2,
        'height': 2,
        'steps': 3,
      });
      expect(_part(output, 'board.text'), '##\n##');
    });

    test('Gleiter-Drucker', () async {
      final output = await runOk('gameoflife', {
        'mode': 'encode',
        'input': 'A',
      });
      expect(_part(output, 'gameoflife.alive'), '3270');
      expect(
        _part(output, 'gameoflife.rle'),
        startsWith('x = 1231, y = 388, rule = B3/S23'),
      );
      expect(
        (await runErr('gameoflife', {'mode': 'encode', 'input': 'A€'})).code,
        'error_gameoflife_sign',
      );
    });

    test('Antippen schaltet um', () {
      final board = const GameOfLifeTool().boardInput(const {
        'board': '',
        'width': 3,
        'height': 2,
      });
      final text = board.toggled!('', 'r2c3');
      expect(text, '...\n..#');
      expect(board.toggled!(text, 'r2c3'), '');
    });
  });

  group('Nonogramm', () {
    Future<ToolOutput> solve(String rows, String columns, {int number = 1}) =>
        runOk('nonogramsolver', {
          'mode': 'decode',
          'rows': rows,
          'columns': columns,
          'number': number,
        });

    test('eindeutig und mehrdeutig', () async {
      final one = await solve('1\n0', '1\n0');
      expect(_part(one, 'board.text'), '#.\n..');
      expect(_part(one, 'board.count'), isNull);
      final two = await solve('1;1', '1;1');
      expect(_part(two, 'board.count'), '2');
      expect(
        {
          _part(two, 'board.text'),
          _part(await solve('1;1', '1;1', number: 2), 'board.text'),
        },
        {'#.\n.#', '.#\n#.'},
      );
    });

    test('JSON wie von nonograms.org', () async {
      final output = await solve(
        '{"columns":[[1],[0],[1],[0],[1],[0],[1],[0],[1],[0],[1]],'
            '"rows":[[1,1,1],[0],[1,1,1]]}',
        '',
      );
      expect(_part(output, 'board.count'), '20');
    });

    test('Zählung stimmt mit Durchprobieren überein', () {
      for (var picture = 0; picture < 512; picture += 7) {
        CellGrid grid(int bits) {
          final result = CellGrid(3, 3);
          for (var i = 0; i < 9; i++) {
            result.cells[i] = (bits >> i) & 1;
          }
          return result;
        }

        final hints = hintsOf(grid(picture));
        final expected = [
          for (var bits = 0; bits < 512; bits++)
            if ('${hintsOf(grid(bits))}' == '$hints') grid(bits).text,
        ];
        expect(
          solveNonogram(hints).nonNulls.map((grid) => grid.text),
          unorderedEquals(expected),
        );
      }
    });

    test('Fehler', () async {
      Future<AppException> error(String rows, String columns) => runErr(
        'nonogramsolver',
        {'mode': 'decode', 'rows': rows, 'columns': columns},
      );
      expect((await error('1;3', '1;1')).fields, containsPair('at', 2));
      expect((await error('1;x', '1;1')).code, 'error_nonogramsolver_rows');
      expect((await error('2;1', '1;1')).code, 'error_nonogramsolver_sum');
      expect((await error('2;0', '2;0')).code, 'error_board_unsolvable');
      expect((await error('1', '')).code, 'error_nonogramsolver_empty');
      expect((await error('{"rows":1}', '')).code, 'error_nonogramsolver_json');
    });

    test('Zeichnung und Bild werden zu Hinweisen', () async {
      final drawn = await runOk('nonogramsolver', {
        'mode': 'encode',
        'board': '##.#\n#..#',
        'width': 5,
        'height': 3,
      });
      expect(_part(drawn, 'nonogramsolver.rows'), '2 1\n1 1\n0');
      expect(_part(drawn, 'nonogramsolver.columns'), '2\n1\n0\n2\n0');
      expect(_part(drawn, 'board.count'), '1');
      final image = await runOk('nonogramsolver', {
        'mode': 'encode',
        'file': FileValue(
          '431.png',
          File('test/resources/nonogram_431.png').readAsBytesSync(),
        ),
        'board': '',
        'width': 10,
        'height': 10,
      });
      // Wie in der alten App.
      expect(
        _part(image, 'nonogramsolver.rows'),
        '0\n1\n1 1 3\n3 1\n1 2 1\n1 3\n3 1\n1\n1\n1',
      );
    });
  });

  group('Wortarithmetik', () {
    Future<ToolOutput> solve(
      String equations, {
      String kind = 'letters',
      Map<String, Object?> more = const {},
    }) => runOk('verbal_arithmetic', {
      'equations': equations,
      'kind': kind,
      ...more,
    });
    Future<String?> solution(
      String equations, {
      String kind = 'letters',
    }) async => _part(await solve(equations, kind: kind), 'board.solution');

    test('Beispiele der alten App: Ziffer je Buchstabe', () async {
      const examples = {
        'BASE + BALL == GAMES': '7483 + 7455 == 14938',
        'BASE ++ BALL == GAMES': '7483 ++ 7455 == 14938',
        'ELEVEN + NINE + FIVE + FIVE = THIRTY':
            '797275 + 5057 + 4027 + 4027 = 810386',
        'THREE+THREE+ TWO+TWO+ ONE=ELEVEN': '84611+84611+ 803+803+ 391=171219',
        'LBRLQQR + LBBBESL + LBRERQR + LBBBEVR = BBEKVMGL':
            '8308440 + 8333218 + 8302040 + 8333260 = 33276958',
        'ZEROES + ONES = BINARY': '698392 + 3192 = 701584',
        'COUPLE + COUPLE = QUARTET': '653924 + 653924 = 1307848',
        'DO + YOU + FEEL = LUCKY': '57 + 870 + 9441 = 10368',
        'abcde * A = eeeeee': '79365 * 7 = 555555',
        'a9bc - 4bdc = de5f': '7982 - 4832 = 3150',
        '7a12 + bcd = 7bd7': '7012 + 345 = 7357',
        'ABCB+DEAF=GFFB\nAEEF+AHG=AGIG\nEBB*AH=HGCF\n'
                'ABCB-AEEF=EBB\nDEAF/AHG=AH\nGFFB+AGIG=HGCF':
            '1696+2310=4006\n1330+154=1484\n366*15=5490\n'
            '1696-1330=366\n2310/154=15\n4006+1484=5490',
      };
      for (final MapEntry(:key, :value) in examples.entries) {
        expect(await solution(key), value, reason: key);
      }
    });

    test('Formel mit den Werten', () async {
      final output = await solve(
        'SEND+MORE=MONEY',
        more: {'formula': 'N [EM] [MD-O].[RSY] E [R] [YS.NOR]'},
      );
      expect(
        _part(output, 'verbal_arithmetic.formula'),
        'N 51 17.892 E 8 29.608',
      );
    });

    test('führende Nullen', () async {
      Future<String?> count(bool zeros) async => _part(
        await solve('A = A', more: {'leading_zeros': zeros}),
        'board.count',
      );
      expect(await count(false), '9');
      expect(await count(true), '10');
    });

    test('Beispiele der alten App: Zahl je Wort', () async {
      expect(
        await solution(
          'schnee*mann=1428\nschleife-baum=12\n'
          'schnee*schleife=840\nmann-baum=33',
          kind: 'words',
        ),
        '28*51=1428\n30-18=12\n28*30=840\n51-18=33',
      );
      expect(
        await solution(
          'A+A*A=72\nA+3*B+5*B=3*C+2*D\nA+4*C=C+20\n2*A+C-2=3*D',
          kind: 'words',
        ),
        '8+8*8=72\n8+3*2+5*2=3*4+2*6\n8+4*4=4+20\n2*8+4-2=3*6',
      );
    });

    test('Gitter: Zeilen und Spalten', () async {
      const grid =
          'ABCB + DEAF = GFFB\n  -     /     +\n'
          'AEEF + AHG = AGIG\n  =     =     =\nEBB * AH = HGCF';
      expect(equationLines(grid), [
        'ABCB + DEAF = GFFB',
        'AEEF + AHG = AGIG',
        'EBB * AH = HGCF',
        'ABCB - AEEF = EBB',
        'DEAF / AHG = AH',
        'GFFB + AGIG = HGCF',
      ]);
      expect(await solution(grid), startsWith('1696 + 2310 = 4006'));
      // Die letzte Zeile nennt nur die Ergebnisse der Spalten.
      expect(equationLines('A + B = 7\n* -\nC + D = 9\n= =\n8 1'), [
        'A + B = 7',
        'C + D = 9',
        'A * C = 8',
        'B - D = 1',
      ]);
    });

    test('Teilen wird genau gerechnet', () async {
      final count = _part(await solve('A/B=C/D'), 'board.count')!;
      final last = await solve('A/B=C/D', more: {'number': int.parse(count)});
      final [a, b, c, d] = [
        for (final match in RegExp(
          r'\d',
        ).allMatches(_part(last, 'board.solution')!))
          int.parse(match[0]!),
      ];
      expect(a * d, b * c);
      expect(a / b, isNot(a ~/ b));
    });

    test('Fehler', () async {
      Future<String> code(String equations, {String kind = 'letters'}) async =>
          (await runErr('verbal_arithmetic', {
            'equations': equations,
            'kind': kind,
          })).code;
      expect(
        await code('ABCDE + FGHIJ = AGHIK'),
        'error_verbal_arithmetic_letters',
      );
      expect(
        await code('BASE + BALL === GAMES'),
        'error_verbal_arithmetic_equation',
      );
      expect(await code('A + '), 'error_verbal_arithmetic_equation');
      expect(await code('1 + 1 = 2'), 'error_verbal_arithmetic_empty');
      expect(await code('A + B = 99'), 'error_board_unsolvable');
      expect(
        await code('A + B = 0', kind: 'words'),
        'error_verbal_arithmetic_words',
      );
    });
  });
}
