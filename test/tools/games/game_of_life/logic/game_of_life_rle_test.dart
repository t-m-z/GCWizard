import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/games/game_of_life/logic/game_of_life.dart';
import 'package:gc_wizard/utils/file_utils/gcw_file.dart';

void main() {
  group("GameOfLife.importRLE:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // glider
      {'input': 'x = 3, y = 3, rule = B3/S23\nbob\$2bo\$3o!', 'expectedOutput': ['.#.', '..#', '###']},
      // several runs of living cells in one line
      {'input': 'x = 7, y = 2, rule = B3/S23\n2ob2obo\$o3b3o!', 'expectedOutput': ['##.##.#', '#...###']},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var file = GCWFile(name: 'test.rle', bytes: Uint8List.fromList(utf8.encode(elem['input'] as String)));
        var _actual = importRLE(file)!
            .currentBoard
            .map((row) => row.map((cell) => cell ? '#' : '.').join())
            .toList();
        expect(_actual, elem['expectedOutput']);
      });
    }
  });
}
