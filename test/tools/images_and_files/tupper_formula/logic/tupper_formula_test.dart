import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/images_and_files/tupper_formula/logic/tupper_formula.dart';

void main() {
  group("TupperFormula.custom:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'board': [[0, 0, 1], [1, 1, 0]], 'colors': 2, 'expectedOutput': '001\n110'},
      // fewer colors on the board than chosen
      {'board': [[0, 7], [0, 0]], 'colors': 8, 'expectedOutput': '07\n00'},
      {'board': [[3, 3], [3, 3]], 'colors': 4, 'expectedOutput': '33\n33'},
      // colors that are not available any more are shown in black
      {'board': [[5, 0], [0, 1]], 'colors': 4, 'expectedOutput': '10\n01'},
    ];

    for (var elem in _inputsToExpected) {
      test('board: ${elem['board']} colors: ${elem['colors']}', () {
        var board = elem['board'] as List<List<int>>;
        var width = board[0].length;
        var height = board.length;
        var colors = elem['colors'] as int;
        var k = TupperData(content: board, width: width, height: height).getK(false, colors: colors);

        expect(kToImage(k.toString(), false, width, height, colors), elem['expectedOutput']);
      });
    }
  });

  group("TupperFormula.original:", () {
    var board = List.generate(17, (y) => List.generate(106, (x) => (x * y + x) % 3 == 0 ? 1 : 0));
    var image = board.map((row) => row.join()).join('\n');
    var k = TupperData(content: board, width: 106, height: 17).getK(true);

    test('round trip', () {
      expect(kToImage(k.toString(), true, 106, 17, 2), image);
    });

    test('larger k shows the lowest columns', () {
      var larger = k + (BigInt.from(5) << 1802) * BigInt.from(17);
      expect(kToImage(larger.toString(), true, 106, 17, 2), image);
    });

    test('invalid k', () {
      expect(kToImage((k + BigInt.one).toString(), true, 106, 17, 2), '');
      expect(kToImage('', true, 106, 17, 2), '');
      expect(kToImage('', false, 106, 17, 2), '');
    });
  });
}
