import 'dart:typed_data';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/utils/file_utils/file_utils.dart';

void main() {
  group("FileUtils.getFileType:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input': [0x1F, 0x8B, 0x08, 0x00, 0x00], 'expectedOutput': FileType.GZIP},
      {'input': [0x1F, 0x8B, 0x08, 0x08, 0x00], 'expectedOutput': FileType.GZIP},
      {'input': [0x52, 0x61, 0x72, 0x21, 0x1A, 0x07, 0x00], 'expectedOutput': FileType.RAR},
      {'input': [0x30, 0x26, 0xB2, 0x75, 0x8E], 'expectedOutput': FileType.WMV},
      // too short for the type of a RIFF file
      {'input': [0x52, 0x49, 0x46, 0x46], 'expectedOutput': FileType.TXT},
      {'input': [0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x41, 0x56, 0x45], 'expectedOutput': FileType.WAV},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        expect(getFileType(Uint8List.fromList(elem['input'] as List<int>)), elem['expectedOutput']);
      });
    }
  });
}
