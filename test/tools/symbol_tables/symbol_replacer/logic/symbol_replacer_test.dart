import 'dart:io' as io;
import 'dart:typed_data';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/symbol_tables/symbol_replacer/logic/symbol_replacer.dart';
import 'package:image/image.dart' as Image;
import 'package:path/path.dart' as path;

var testDirPath = 'test/tools/symbol_tables/symbol_replacer/resources/';

Uint8List _getFileData(String name) {
  io.File file = io.File(path.join(testDirPath, name));
  return file.readAsBytesSync();
}

/// '#' is a dark square of 4 x 4 pixels
Image.Image _picture(List<String> rows) {
  var image = Image.Image(width: rows.first.length * 4, height: rows.length * 4);
  for (var pixel in image) {
    var value = rows[pixel.y ~/ 4][pixel.x ~/ 4] == '#' ? 0 : 255;
    pixel.setRgb(value, value, value);
  }
  return image;
}

void main() {

  group("symbol_replacer.replaceSymbols:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : 'dancing_man1.png', 'expectedOutput' : 4},
      {'input' : 'dancing_man2.png', 'expectedOutput' : 1},
    ];


    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () async {
        var _actual = await replaceSymbols(_getFileData(elem['input'] as String), 50, 80);
        expect(_actual?.symbols.length, elem['expectedOutput']);
      });
    }
  });

  group("symbol_replacer.split:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // the last row and column belong to the symbol
      {'input' : ['.....', '.##..', '.##..', '.....'], 'expectedOutput' : [[4, 4, 8, 8]]},
      // no empty row or no empty column
      {'input' : ['#..#', '#..#'], 'expectedOutput' : [[0, 0, 4, 8], [12, 0, 4, 8]]},
      {'input' : ['####', '....'], 'expectedOutput' : [[0, 0, 16, 4]]},
      {'input' : ['##', '##'], 'expectedOutput' : [[0, 0, 8, 8]]},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () async {
        var _actual = await replaceSymbols(Image.encodePng(_picture(elem['input'] as List<String>)), 50, 80);
        expect(_actual!.symbols.map((symbol) =>
            [symbol.refPoint.dx, symbol.refPoint.dy, symbol.bmp.width, symbol.bmp.height]).toList(), elem['expectedOutput']);
      });
    }
  });

  group("symbol_replacer.mergeDistance:", () {
    // gaps of 4, 12 and 12 pixels, merge distance is half of the gap
    var image = Image.encodePng(_picture(['.............', '.#.#...#...#.', '.............']));
    List<Map<String, Object?>> _inputsToExpected = [
      {'mergeDistance' : 0.0, 'expectedOutput' : 4},
      {'mergeDistance' : 2.5, 'expectedOutput' : 3},
      {'mergeDistance' : 6.5, 'expectedOutput' : 1},
    ];

    for (var elem in _inputsToExpected) {
      test('mergeDistance: ${elem['mergeDistance']}', () async {
        var _actual = await replaceSymbols(image, 50, 80, mergeDistance: elem['mergeDistance'] as double);
        expect(_actual!.symbols.length, elem['expectedOutput']);
      });
    }
  });

  group("symbol_replacer.similarity:", () {
    test('only the upper left corner differs', () {
      var image1 = _picture(['.#.#.#.#', '#.#.#.#.', '.#.#.#.#', '#.#.#.#.', '.#.#.#.#', '#.#.#.#.', '.#.#.#.#', '#.#.#.#.']);
      var image2 = _picture(['##.#.#.#', '#.#.#.#.', '.#.#.#.#', '#.#.#.#.', '.#.#.#.#', '#.#.#.#.', '.#.#.#.#', '#.#.#.#.']);
      expect(ImageHashing.SimilarityImage(image1, image1), 100);
      expect(ImageHashing.SimilarityImage(image1, image2), 63 * 100 / 64);
    });
  });
}
