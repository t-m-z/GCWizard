import 'dart:io' as io;
import 'dart:typed_data';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/piet/logic/piet_image_reader.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/piet/logic/piet_language.dart';
import 'package:path/path.dart' as path;

var testDirPath = 'test/tools/crypto_and_encodings/esoteric_programming_languages/piet/resources/';

Uint8List _getFileData(String name) {
  io.File file = io.File(path.join(testDirPath, name));
  return file.readAsBytesSync();
}

void main() {
  group("piet.interpretPiet:", () {
    List<Map<String, Object?>> _inputsToExpected = [

      {'input' : 'piet_nhello.gif', 'inputText' : '', 'expectedOutput' : 'hello world!\n'},
      {'input' : 'piet_hello_world.png', 'inputText' : null, 'expectedOutput' : 'Hello world!'},
      {'input' : 'piet_hello_world_big.png', 'inputText' : null, 'expectedOutput' : 'Hello world!'},
      {'input' : 'Piet_hello_artistic.gif', 'inputText' : null, 'expectedOutput' : 'Hello, world!\n'},
      {'input' : 'piet_helloworld_mondrian_big.png', 'inputText' : null, 'expectedOutput' : 'Hello, world!\n'},
      {'input' : 'Piet_nprime.gif', 'inputText' : '5', 'expectedOutput' : 'Y\n'},
      {'input' : 'Piet_nprime.gif', 'inputText' : '6', 'expectedOutput' : 'N\n'},
      {'input' : 'Piet_nprime.gif', 'inputText' : '7', 'expectedOutput' : 'Y\n'},

      {'input' : 'piet_hi.png', 'inputText' : '', 'expectedOutput' : 'Hi\n'},
      {'input' : 'piet_loop.gif', 'inputText' : '', 'expectedOutput' : '10\n9\n8\n7\n6\n5\n4\n3\n2\n1\n'},
      {'input' : 'Piet_nfib.gif', 'inputText' : '', 'expectedOutput' : '0\n1\n1\n2\n3\n5\n8\n13\n21\n34\n55\n89\n144\n233\n377\n610\n987\n'},
      {'input' : 'piet_erat2_big.png', 'inputText' : '5', 'expectedOutput' : ''},
      {'input' : 'piet_hanoi_big.gif', 'inputText' : null, 'expectedOutput' : '-5\b2-6 0\b'},

      {'input' : 'Piet_alpha_filled.png', 'inputText' : '', 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyz'},
      {'input' : 'Piet_fizzbuzz.png', 'inputText' : '', 'expectedOutput' : '1\n2\nFizz\n4\nBuzz\nFizz\n7\n8\nFizz\nBuzz\n11\nFizz\n13\n14\nFizzBuzz\n16\n'},
      {'input' : 'piet_factorial_big.png', 'inputText' : '3', 'expectedOutput' : '6'},
      {'input' : 'piet_factorial_big.png', 'inputText' : '5', 'expectedOutput' : '120'},
      {'input' : 'piet_factorial_big.png', 'inputText' : '7', 'expectedOutput' : '5040'},
      {'input' : 'Piet_power2_big.png', 'inputText' : '5 2', 'expectedOutput' : '25'},
      {'input' : 'Piet_tetris.png', 'inputText' : '', 'expectedOutput' : 'Tetris'},
      {'input' : 'piet_coords.png', 'inputText' : '', 'expectedOutput' : 'N 51 01.129 E 013 48.625'},

    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () async {
        var _actual = await interpretPiet(PietImageReader().readImage(_getFileData(elem['input'] as String))!, elem['inputText'] as String?);
        expect(_actual.output, elem['expectedOutput']);
      });
    }
  });

  group("piet.interpretPiet, ignored commands:", () {
    const colors = [0xFFC0C0, 0xFF0000, 0xC00000, 0xFFFFC0, 0xFFFF00, 0xC0C000, 0xC0FFC0, 0x00FF00, 0x00C000,
      0xC0FFFF, 0x00FFFF, 0x00C0C0, 0xC0C0FF, 0x0000FF, 0x0000C0, 0xFFC0FF, 0xFF00FF, 0xC000C0];
    // one row of blocks: the size of the first one, then command (3 * hue step + lightness step) and size
    List<List<int>> program(int first, List<(int, int)> steps) {
      var hue = 0, light = 0;
      var row = List.filled(first, 0xFFC0C0, growable: true);
      for (var (command, size) in steps) {
        hue = (hue + command ~/ 3) % 6;
        light = (light + command % 3) % 3;
        row.addAll(List.filled(size, colors[hue * 3 + light]));
      }
      return [for (var color in row) [color]];
    }

    // push 1, pop 2, divide 6, mod 7, not 8, in(number) 14, out(number) 16
    for (var (name, first, steps, expected) in <(String, int, List<(int, int)>, String)>[
      ('7 / 0', 7, [(1, 1), (1, 1), (8, 1), (6, 1), (16, 1), (16, 1), (14, 1)], '07'),
      ('7 mod 0', 7, [(1, 1), (1, 1), (8, 1), (7, 1), (16, 1), (16, 1), (14, 1)], '07'),
      ('0 / 3', 1, [(1, 1), (8, 3), (1, 1), (6, 1), (16, 1), (14, 1)], '0'),
    ]) {
      test(name, () async {
        // stops at the missing input
        expect((await interpretPiet(program(first, steps), null)).output, expected);
      });
    }
  });
}
