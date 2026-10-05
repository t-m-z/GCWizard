import 'dart:io' as io;
import 'dart:typed_data';
import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';
import 'package:path/path.dart' as path;

var testDirPath = 'test/tools/images_and_files/jabcode/resources/';

Uint8List _getFileData(String name) {
  io.File file = io.File(path.join(testDirPath, name));
  return file.readAsBytesSync();
}

void main() {

  group("jabcode.scanBytes:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input': '1.png', 'expectedOutput' : (Data: 'Mike', DecodeStatus: '')},
      {'input': '2.png', 'expectedOutput' : (Data: 'Welcome to Wikipedia, the free encyclopedia that anyone can edit.', DecodeStatus: '')},
      {'input': '3.png', 'expectedOutput' : (Data: 'Welcome to Wikipedia, the free encyclopedia that anyone can edit.', DecodeStatus: '')},
      {'input': '4.jpg', 'expectedOutput' : (Data: null, DecodeStatus: DecodeResult.NotDetectable.toString())},
      {'input': '4.png', 'expectedOutput' : (Data: null, DecodeStatus: DecodeResult.NotDetectable.toString())},
      {'input': 'JAB-code.png', 'expectedOutput' : (Data: null, DecodeStatus: DecodeResult.NotDetectable.toString())},


    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () async {
        Uint8List content = _getFileData(elem['input'] as String);
        var _actual = await scanBytes(content);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("jabcode.generateJabCode:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      // {'input': '1.png', 'expectedOutput' : (Data: 'Mike', DecodeStatus: '')},
      // {'input': '2.png', 'expectedOutput' : (Data: 'Welcome to Wikipedia, the free encyclopedia that anyone can edit.', DecodeStatus: '')},
      // {'input': '3.png', 'expectedOutput' : (Data: 'Welcome to Wikipedia, the free encyclopedia that anyone can edit.', DecodeStatus: '')},
      {'input': 'Mike', 'expectedOutput' : _getFileData('1.png')},


    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () async {
        var _actual = await generateJabCode(elem['input'] as String);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });
}
