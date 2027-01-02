import 'package:gcw_core/domain/boards/triangle_board.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/games/numberpyramidsolver/logic/pyramid.dart';
import 'package:gcw_core/tools/games/numberpyramidsolver/logic/pyramid_board.dart';
import 'package:gcw_core/tools/games/numberpyramidsolver/run.dart';
import 'package:gcw_core/tools/games/sudokusolver/run.dart';
import 'package:gcw_core/tools/games/wordokusolver/run.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

String _part(ToolOutput output, String key) =>
    ((output as SectionsOutput).sections
                .where((section) => section.labelKey == key)
                .firstOrNull
                ?.output
            as TextOutput?)
        ?.value ??
    '1';

void main() {
  Future<(String, String)> solve(
    String tool,
    String board, {
    Map<String, Object?> more = const {},
  }) async {
    final output = await runOk(tool, {'board': board, 'number': 1, ...more});
    return (
      _part(output, 'board.text').replaceAll('\n', ''),
      _part(output, 'board.count'),
    );
  }

  Future<AppException> fail(
    String tool,
    String board, {
    Map<String, Object?> more = const {},
  }) => runErr(tool, {'board': board, 'number': 1, ...more});

  // Beispiele der alten App: Rätsel, Lösung, Zahl der Lösungen.
  const examples = {
    'sudokusolver': [
      (
        '450000060007940000080001007001000005008700400069430001010560072200100003000302000',
        '452873169137946528986251347341628795528719436769435281813564972294187653675392814',
        '1',
      ),
      (
        '000024307900060000700000000000500794065000000000803000054000060000000059003408000',
        '586924317941367582732185946328516794465279138179843625254791863817632459693458271',
        '1',
      ),
    ],
    'tridokusolver': [
      (
        '600402080003072100100005000002000803060050030070800537001006540001040006004020030',
        '613472589543172137198645249862579863962159834172827537421596546781346896734829135',
        '1',
      ),
      (
        '000056008002003003000000004060073000860900190001000247060207398000500090000041000',
        '431956728982153223579684174168473695865932198421767247864257398314593195738641256',
        '1',
      ),
      (
        '860100507007010010290580409007000096007500502010936590080180528074000627000300640',
        '862193547587213213296587449687431596287521562714936593489189528374918627364317645',
        '1',
      ),
      (
        '000402080003072100100005000002000803060050030070800537001006540001040006004020030',
        '613472589543172137198645249862579863962159834172827537421596546781346896734829135',
        '2',
      ),
      (
        '800052640007150015040090030490208600070600000310001000000002402008003143080019050',
        '873152649697158315843697232497218645975683659318741642972172432428753143589619856',
        '1',
      ),
    ],
    'wordokusolver': [
      (
        '.GS...R.N...RHU...E................EN...UA..W....G..A..W...S...R......H..SE..NA..',
        'HGSAEWRUNWANRHUSEGERUSNGHWAGUAWSHNRENHREUAGSWSEWNGRUAHAWHGRSENURNGUAEWHSUSEHWNAGR',
        '1',
      ),
      (
        '.....T..E.EA.S.MY.H.IMY.A...H....IEY.T.....S.PMY....H...P.EHS.T.AH.T.YP.M..I.....',
        'SYMPATHIETEAHSIMYPHPIMYEATSAHSTMPIEYITEYHAPSMPMYEISTHAYIPAEHSMTEAHSTMYPIMSTIPYEAH',
        '1',
      ),
    ],
  };

  for (final MapEntry(key: tool, value: cases) in examples.entries) {
    test('$tool: Beispiele der alten App', () async {
      final more = tool == 'wordokusolver'
          ? {'letters': 'ABCDEFGHI'}
          : const <String, Object?>{};
      for (final (board, solution, count) in cases) {
        final (text, found) = await solve(tool, board, more: more);
        expect(found, count);
        // Bei mehreren Lösungen ist die Reihenfolge nicht festgelegt.
        if (count == '1') expect(text, solution);
      }
    });
  }

  group('Sudoku', () {
    test('Leerzeichen, Striche und Punkte beim Einfügen', () async {
      const board =
          '45. | ... | .6.\n..7 | 94. | ...\n.8. | ..1 | ..7\n'
          '---+---+---\n'
          '..1 | ... | ..5\n..8 | 7.. | 4..\n.69 | 43. | ..1\n'
          '---+---+---\n'
          '.1. | 56. | .72\n2.. | 1.. | ..3\n... | 3.2 | ...';
      expect((await solve('sudokusolver', board)).$2, '1');
    });

    test('leeres Brett: höchstens 1000 Lösungen', () async {
      expect((await solve('sudokusolver', '.' * 81)).$2, '≥ 1000');
      final last = await runErr('sudokusolver', {
        'board': examples['sudokusolver']!.first.$1,
        'number': 2,
      });
      expect(last.code, 'error_board_number');
    });

    test('Fehler', () async {
      expect((await fail('sudokusolver', '123')).code, 'error_board_cells');
      expect(
        (await fail('sudokusolver', '11${'.' * 79}')).code,
        'error_board_conflict',
      );
      expect(
        (await fail('sudokusolver', 'A${'.' * 80}')).code,
        'error_board_digit',
      );
      // Rechts oben passt keine Ziffer mehr.
      expect(
        (await fail(
          'sudokusolver',
          '12345678.\n${'.' * 9}\n${'.' * 9}\n........9${'.' * 45}',
        )).code,
        'error_board_unsolvable',
      );
    });

    test('Eingabe auf dem Brett', () {
      final board = const SudokuTool().boardInput(const {});
      final text = board.typed('', 'r2c3', '7');
      expect(text.split('\n')[1], '..7......');
      expect(board.typed(text, 'r2c3', '8').split('\n')[1], '..8......');
      expect(board.erased(text, 'r2c3'), '');
    });
  });

  group('Wordoku', () {
    test('fehlende Buchstaben kommen aus dem Feld, dann Ziffern', () async {
      final (text, _) = await solve(
        'wordokusolver',
        'X${'.' * 80}',
        more: {'letters': 'abc'},
      );
      expect(text.split('').toSet(), {...'XABC12345'.split('')});
    });

    test('Tasten: Buchstaben vom Brett gehen vor', () {
      List<String> keys(String board) => const WordokuTool().boardInput({
        'board': board,
        'letters': 'ABCDEFGHI',
      }).keys;
      expect(keys('').join(), 'ABCDEFGHI');
      expect(keys('.GS...R.N...RHU...E.......W.A').join(), 'AEGHNRSUW');
    });

    test('zehn verschiedene Buchstaben', () async {
      expect(
        (await fail(
          'wordokusolver',
          'ABCDEFGHIJ${'.' * 71}',
          more: {'letters': ''},
        )).code,
        'error_wordokusolver_letters',
      );
    });
  });

  group('Tridoku', () {
    test('Aufbau: 15 Gruppen aus neun Dreiecken', () {
      expect(tridokuBoard.units, hasLength(15));
      for (final unit in tridokuBoard.units) {
        expect(unit.toSet(), hasLength(9));
      }
      // Die neun großen Dreiecke überdecken das Brett.
      expect(
        tridokuBoard.units.skip(6).expand((unit) => unit).toSet(),
        hasLength(81),
      );
    });

    test(
      'Vorgaben, die sich an einer Ecke berühren, widersprechen sich',
      () async {
        // Die Spitze und die Mitte der zweiten Reihe teilen eine Seite.
        expect(
          (await fail('tridokusolver', '5.5${'.' * 78}')).code,
          'error_board_conflict',
        );
      },
    );
  });

  group('Zahlenpyramide', () {
    Future<(String, String)> pyramid(
      String board,
      int rows, [
      int n = 1,
    ]) async {
      final output = await runOk('numberpyramidsolver', {
        'rows': rows,
        'board': board,
        'number': n,
      });
      return (_part(output, 'board.text'), _part(output, 'board.count'));
    }

    test('Beispiele der alten App', () async {
      expect(await pyramid('.\n. .\n3 . 4\n. 2 2 .', 4), (
        '15\n7 8\n3 4 4\n1 2 2 2',
        '1',
      ));
      expect(await pyramid('.\n. .\n3 . 4\n. 2 . .', 4), (
        '11\n5 6\n3 2 4\n1 2 0 4',
        '5',
      ));
      expect(await pyramid('. . . 3 . 4 . 2 . .', 4, 5), (
        '19\n9 10\n3 6 4\n1 2 4 0',
        '5',
      ));
    });

    test('Vorgaben unten bleiben, keine Lösung doppelt', () async {
      // Die alte App nannte hier sechs und zehn Lösungen.
      expect((await pyramid('13\n. .\n8 . .', 3)).$2, '3');
      expect((await pyramid('24\n. .\n7 . .', 3)).$2, '9');
    });

    test('alle Lösungen einer kleinen Pyramide', () {
      final found = pyramidBases([
        [10],
        [null, null],
        [null, null, null],
      ]).nonNulls.map((base) => base.join(' ')).toList();
      final expected = [
        for (var a = 0; a <= 10; a++)
          for (var b = 0; b <= 10; b++)
            for (var c = 0; c <= 10; c++)
              if (a + 2 * b + c == 10) '$a $b $c',
      ];
      expect(found, expected);
    });

    List<String> bases(String text) =>
        pyramidBases(readPyramid(text, text.split('\n').length).pyramid)
            .nonNulls
            .take(1000)
            .map((base) => base.join(' '))
            .toList();

    test('wenige bekannte Steine in acht Reihen', () {
      final found = pyramidBases(
        readPyramid(
          '68492\n. 33535\n17942 17015 .\n. 8584 8431 .\n. . . . .\n'
          '. . . . . .\n. . . . . . .\n. . . . . . 412 .',
          8,
        ).pyramid,
      ).take(50).nonNulls;
      expect(found, isNotEmpty);
    });

    test('Steine unter keinem bekannten bleiben bis 1000', () {
      // Der mittlere Stein darf größer sein, weil ihn 2400 begrenzt.
      final found = bases('.\n. .\n. 2400 .\n. 1200 . .');
      expect(found, hasLength(1000));
      expect(found.first, '0 1200 1200 0');
      expect(bases('.\n2400 .\n. . .\n1 . . 7').length, 1000);
    });

    test('zu viele Möglichkeiten: gefundene Lösungen mit Hinweis', () async {
      Future<Result<ToolOutput>> run(int maxSteps, int number) =>
          NumberPyramidTool(maxSteps: maxSteps)
              .run((rows: 4, board: '60', number: number), RunContext());
      AppException error(Result<ToolOutput> result) =>
          (result as Err<ToolOutput>).error;

      final found = (await run(50, 1) as Ok<ToolOutput>).value;
      final count =
          (found as SectionsOutput).sections.first.output as TextOutput;
      expect(count.value, startsWith('≥ '));
      expect(count.noticeKey, 'numberpyramidsolver.stopped');
      expect(
        error(await run(50, 1000)).code,
        'error_numberpyramidsolver_found',
      );
      expect(error(await run(2, 1)).code, 'error_numberpyramidsolver_many');
      expect(pyramidSteps(20), 100000);
      expect(pyramidSteps(2), 2000000);
    });

    test('unlösbar in zehn Reihen', () async {
      // Vorher lief die Suche in die Zeitgrenze.
      const text =
          '.\n. .\n. . .\n. 26476 . .\n11146 . . . .\n'
          '. 5885 . . 6476 .\n. . . . . . .\n. . . 2004 . . . .\n'
          '. . . . 961 . . 859 .\n. . . . . . . . . 627';
      final error = await fail('numberpyramidsolver', text, more: {'rows': 10});
      expect(error.code, 'error_board_unsolvable');
    });

    test('20 Reihen, nur der rechte Rand ist bekannt', () async {
      final base = [for (var i = 0; i < 20; i++) i * 7 % 10];
      final full = pyramidOver(base);
      final found = pyramidBases([
        for (final row in full)
          [...List<int?>.filled(row.length - 1, null), row.last],
      ]).nonNulls.toList();
      expect(found, [base]);
    });

    test('Fehler', () async {
      Future<String> code(String board, {int rows = 3}) async =>
          (await fail('numberpyramidsolver', board, more: {'rows': rows})).code;
      expect(await code('1 2'), 'error_board_unsolvable');
      expect(await code('5\n3 3'), 'error_board_unsolvable');
      expect(await code('5\n3 3 3'), 'error_numberpyramidsolver_stone');
      expect(await code('5\nx 3'), 'error_numberpyramidsolver_stone');
      expect(await code('123456'), 'error_numberpyramidsolver_stone');
    });

    test('Eingabe auf dem Brett', () {
      final board = const NumberPyramidTool().boardInput(const {'rows': 2});
      expect(board, isA<BoardInput>());
      var text = board.typed('', 'r2c1', '1');
      text = board.typed(text, 'r2c1', '2');
      expect(text, '.\n12 .');
      expect(board.erased(text, 'r2c1'), '.\n1 .');
      expect(readPyramid(text, 2).pyramid, [
        [null],
        [12, null],
      ]);
    });
  });
}
