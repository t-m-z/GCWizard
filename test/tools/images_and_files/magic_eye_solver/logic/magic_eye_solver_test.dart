import 'dart:io' as io;
import 'dart:typed_data';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/images_and_files/magic_eye_solver/logic/magic_eye_solver.dart';
import 'package:image/image.dart' as Image;
import 'package:path/path.dart' as path;

var testDirPath = 'test/tools/images_and_files/magic_eye_solver/resources/';

Uint8List _getFileData(String name) {
  io.File file = io.File(path.join(testDirPath, name));
  return file.readAsBytesSync();
}

void main() {

  group("magic_eye_solver.decodeImageAsync:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : 'atomium.jpg', 'expectedOutput' : 70},
      {'input' : 'dino.png', 'expectedOutput' : 120},
      {'input' : 'dino2.png', 'expectedOutput' : 120},
      {'input' : 'dolphins.jpg', 'expectedOutput' : 57},
      {'input' : 'planet.jpg', 'expectedOutput' : 57},
      {'input' : 'shark.jpg', 'expectedOutput' : 140},
      {'input' : 'thumbsup.jpg', 'expectedOutput' : 56},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () async {
        var _actual = await decodeImage(_getFileData(elem['input'] as String), null, null);
        expect(_actual?.displacement, elem['expectedOutput']);
      });
    }
  });

  group("magic_eye_solver.small images and offsets:", () {
    Uint8List _image(int width) {
      var image = Image.Image(width: width, height: 20);
      for (var pixel in image) {
        pixel.setRgb(pixel.x * 37 % 256, pixel.y, 0);
      }
      return Image.encodePng(image);
    }

    test('image too small', () async {
      for (var width in [5, 29, 32]) {
        expect(await decodeImage(_image(width), null, null), null);
      }
      expect(await decodeImage(_image(33), null, null), isNotNull);
    });

    test('offset outside of the image', () async {
      expect((await decodeImage(_image(50), null, -3))!.displacement, 0);
      expect((await decodeImage(_image(50), null, 80))!.displacement, 49);
    });
  });
}
