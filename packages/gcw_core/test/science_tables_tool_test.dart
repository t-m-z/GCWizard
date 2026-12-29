import 'dart:math';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/games/bingo_calls/logic/bingo_call_list.dart';
import 'package:gcw_core/tools/science/lueneburg_calculation_table/logic/coin_table.dart';
import 'package:gcw_core/tools/science/machine_identification_code/logic/tracking_dots.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Map<String, String> _texts(ToolOutput output) => {
  for (final (:labelKey, :output) in (output as SectionsOutput).sections)
    if (output is TextOutput) labelKey: output.value,
};

void main() {
  test('Recycling-Codes', () async {
    final table = (await runOk('recycling', const {})) as TableOutput;
    expect(table.rows, hasLength(48));
    expect(table.rows[2], ['3', 'PVC', 'recycling.code_3']);
    expect(table.rows.where((row) => row.first == '9'), hasLength(2));
  });

  test('Bingo-Rufe von 1 bis 90', () async {
    final table = (await runOk('bingo_calls', const {})) as TableOutput;
    expect(table.rows, hasLength(90));
    expect(table.rows[87].sublist(0, 2), ['88', 'Two fat ladies']);
    for (final (calls, explanation) in bingoCallList) {
      expect([...calls, explanation], everyElement(isNot(isEmpty)));
    }
  });

  group('Druckeridentifizierungscode', () {
    // Beispiele aus GC5NTMR, wie in den Tests der alten App.
    const west =
        '011012013020022024030040054056057067070076077080084085086087090101102103104105106107110114117120124127130134136140151153155';
    const north =
        '010011013014017020023024025026030040054056057067070076077080084085086087090101102103104105106107110115116120122123125126130132137145151153155';

    test('Datum, Uhrzeit und Seriennummer', () async {
      for (final (dots, time, serial) in [
        (west, '2015-03-01 11:40', '00100909'),
        (north, '2015-03-01 11:30', '04335406'),
      ]) {
        final texts = _texts(
          (await runOk('machine_identification_code', {'dots': dots})),
        );
        expect(texts, {
          'machine_identification_code.time': time,
          'machine_identification_code.serial': serial,
        });
      }
    });

    test('Werte der Spalten', () async {
      final dots = dotsInput.readDisplay(north)!;
      expect(
        [
          for (var column = 1; column <= 15; column++)
            columnValue(dots, column),
        ],
        [217, 30, 0, 0, 11, 1, 3, 15, 0, 127, 6, 54, 33, 4, 84],
      );
    });

    test('Paritätsfehler nennt Spalte und Zeile des falschen Punkts', () async {
      final texts = _texts(
        (await runOk('machine_identification_code', {
          'dots': west.replaceFirst('054', ''),
        })),
      );
      expect(texts, {
        'machine_identification_code.wrong_columns': '5',
        'machine_identification_code.wrong_rows': '4',
      });
    });

    test('zwei Codes, unbekannte Punkte', () async {
      expect(
        (await runErr('machine_identification_code', {'dots': '011 012'})).code,
        'error_machine_identification_code_single',
      );
      expect(
        (await runErr('machine_identification_code', {'dots': '018'})).code,
        'error_display_unreadable',
      );
    });
  });

  group('Lüneburger Rechentisch', () {
    test('addiert und zieht ab', () async {
      final random = Random(1);
      for (var i = 0; i < 2000; i++) {
        final a = random.nextInt(5000), b = random.nextInt(5000);
        final sum = coinSteps(a, b, minus: false).last;
        expect((coinsValue(sum.left), coinsValue(sum.right)), (a + b, 0));
        final (high, low) = (max(a, b), min(a, b));
        final difference = coinSteps(high, low, minus: true).last;
        expect(coinsValue(difference.left), high - low);
        expect(coinsValue(difference.right), 0);
      }
    });

    test('Schritte von 4+1 und 5-1', () async {
      String steps(int a, int b, {required bool minus}) => [
        for (final (:left, :right) in coinSteps(a, b, minus: minus))
          '${coinsRoman(left)}|${coinsRoman(right)}',
      ].join(' ');
      expect(steps(4, 1, minus: false), 'IIII|I IIIII| V|');
      expect(steps(5, 1, minus: true), 'V|I IIIII|I IIII|');
      expect(steps(10, 1, minus: true), 'X|I VV|I VIIIII|I VIIII|');
    });

    test('das Tool', () async {
      expect(
        _texts(
          (await runOk('lueneburg_calculation_table', {
            'calculation': '27 + 15',
          })),
        ),
        {'result': '42', 'lueneburg_calculation_table.roman': 'XXXXII'},
      );
      expect(
        _texts(
          (await runOk('lueneburg_calculation_table', {'calculation': '7-7'})),
        ),
        {'result': '0', 'lueneburg_calculation_table.roman': '–'},
      );
      expect(
        (await runErr('lueneburg_calculation_table', {
          'calculation': '3-4',
        })).code,
        'error_lueneburg_calculation_table_negative',
      );
      for (final text in ['5000+1', 'x', '1+2+3', '+']) {
        expect(
          (await runErr('lueneburg_calculation_table', {
            'calculation': text,
          })).code,
          'error_lueneburg_calculation_table_input',
        );
      }
    });

    test('Tippen legt und nimmt Münzen und wechselt das Zeichen', () async {
      expect(coinInput.tapped('', 'lm3'), '1000+0');
      expect(coinInput.tapped('1000+0', 'ri1'), '1000+1');
      expect(coinInput.tapped('1000+1', 'minus'), '1000-1');
      expect(coinInput.tapped('4+1', 'li4'), '3+1');
      expect(coinInput.tapped('1+0', 'li1'), '');
    });

    test('jede Zeichnung bleibt im Rahmen', () async {
      for (final step in coinSteps(4999, 4999, minus: false)) {
        final scene = coinScene(step, minus: false);
        for (final circle in scene.shapes.whereType<PainterCircle>()) {
          expect(circle.x - circle.radius, greaterThanOrEqualTo(0));
          expect(circle.x + circle.radius, lessThanOrEqualTo(scene.width));
          expect(circle.y - circle.radius, greaterThanOrEqualTo(0));
          expect(circle.y + circle.radius, lessThanOrEqualTo(scene.height));
        }
      }
    });
  });
}
