import 'dart:io' as io;
import 'dart:typed_data';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/images_and_files/jabcode/logic/jabcode.dart';
import 'package:image/image.dart' as Image;
import 'package:path/path.dart' as path;

var testDirPath = 'test/tools/images_and_files/jabcode/resources/';

Uint8List _getFileData(String name) {
  io.File file = io.File(path.join(testDirPath, name));
  return file.readAsBytesSync();
}

void main() {

  group("jabcode.scanBytes:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input': 'GC Wizard4.png', 'expectedOutput': (Data: 'GC Wizard', DecodeStatus: '')},
      {'input': 'GC Wizard8.png', 'expectedOutput': (Data: 'GC Wizard', DecodeStatus: '')},
      {'input': '2.png', 'expectedOutput': (Data: 'Welcome to Wikipedia, the free encyclopedia that anyone can edit.', DecodeStatus: '')},
      {'input': '3.png', 'expectedOutput': (Data: 'Welcome to Wikipedia, the free encyclopedia that anyone can edit.', DecodeStatus: '')},
      {'input': '4.png', 'expectedOutput': (Data: 'Welcome to Wikipedia, the free encyclopedia that anyone can edit.', DecodeStatus: '')},
      {'input': '4.jpg', 'expectedOutput': (Data: 'Welcome to Wikipedia, the free encyclopedia that anyone can edit.', DecodeStatus: '')},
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
      {'input': 'GC Wizard', 'colors': 4, 'expectedOutput': _getFileData('GC Wizard4.png')},
      {'input': 'GC Wizard', 'colors': 8, 'expectedOutput': _getFileData('GC Wizard8.png')},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']} ${elem['colors']}', () async {
        var _actual = await generateJabCode(elem['input'] as String, colorCount:elem['colors'] as int, border:0);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("jabcode.roundTrip:", () {
    for (var text in ['Größe € 日本', '€', 'Ł', 'Ã¤', 'Grüße § 5', 'eins\r\nzwei']) {
      test('input: $text', () async {
        final image = await generateJabCode(text, border: 24);
        expect(await scanBytes(image!), (Data: text, DecodeStatus: ''));
      });
    }
  });

  group("jabcode.scanBytes images without code:", () {
    for (var channels in [3, 4]) {
      test('single color, $channels channels', () async {
        final image = Image.Image(width: 100, height: 100, numChannels: channels)
          ..clear(Image.ColorRgba8(255, 200, 0, 255));
        expect(await scanBytes(Image.encodePng(image)),
            (Data: null, DecodeStatus: DecodeResult.NotDetectable.toString()));
      });
    }
  });
}
