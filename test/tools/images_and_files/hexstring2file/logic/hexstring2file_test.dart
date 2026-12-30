import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/images_and_files/hexstring2file/logic/hexstring2file.dart';

void main() {
  group("HexString2File.hexstring2file:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input': '', 'expectedOutput': null},
      {'input': '504B03FF', 'expectedOutput': [0x50, 0x4B, 0x03, 0xFF]},
      {'input': '0x50 0x4B 0x03 0xFF', 'expectedOutput': [0x50, 0x4B, 0x03, 0xFF]},
      {'input': 'AB', 'expectedOutput': [0xAB]},
      {'input': '01010000 11111111', 'expectedOutput': [0x50, 0xFF]},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        expect(hexstring2file(elem['input'] as String), elem['expectedOutput']);
      });
    }
  });
}
