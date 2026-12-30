import 'dart:io' as io;
import 'dart:typed_data';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/common_widgets/async_executer/gcw_async_executer_parameters.dart';
import 'package:gc_wizard/tools/images_and_files/visual_cryptography/logic/visual_cryptography.dart';
import 'package:gc_wizard/utils/list_utils.dart';
import 'package:image/image.dart' as Image;
import 'package:path/path.dart' as path;

var testDirPath = 'test/tools/images_and_files/visual_cryptography/resources/';

Uint8List _getFileData(String name) {
  io.File file = io.File(path.join(testDirPath, name));
  return file.readAsBytesSync();
}

void main() {

  group("visual_cryptography.decodeImagesAsync:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'image1' : 'test1_1.png', 'image2' : 'test1_2.png', 'offsetX' : 0, 'offsetY' : 0, 'expectedOutput' : 'result1.png'},
      {'image1' : 'test2_1.png', 'image2' : 'test2_2.png', 'offsetX' : 2, 'offsetY' : 1, 'expectedOutput' : 'result2.png'},
      {'image1' : 'test3_1.png', 'image2' : 'test3_2.png', 'offsetX' : 2, 'offsetY' : 1, 'expectedOutput' : 'result3.png'},
      {'image1' : 'test4_1.png', 'image2' : 'test4_2.png', 'offsetX' : -3, 'offsetY' : -1, 'expectedOutput' : 'result4.png'},
    ];

    for (var elem in _inputsToExpected) {
      test('image1: ${elem['image1']} image2: ${elem['image2']}', () async {
        var para = (
            image1: _getFileData(elem['image1'] as String),
            image2: _getFileData(elem['image2'] as String),
            offsetX: elem['offsetX'] as int,
            offsetY: elem['offsetY'] as int);
        var _actual = await decodeImagesAsync(GCWAsyncExecuterParameters(para));
        expect(uint8ListEquals(_actual!, _getFileData(elem['expectedOutput'] as String)), true);
      });
    }
  });

  group("visual_cryptography.cleanImage:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'image1' : 'test1_1.png', 'image2' : 'test1_2.png', 'offsetX' : 0, 'offsetY' : 0, 'expectedOutput' : 'result1clean.png'},
      {'image1' : 'test3_1.png', 'image2' : 'test3_2.png', 'offsetX' : 2, 'offsetY' : 1, 'expectedOutput' : 'result3clean.png'},
    ];

    for (var elem in _inputsToExpected) {
      test('image1: ${elem['image1']} image2: ${elem['image2']}', () async {
        var para = (
            image1: _getFileData(elem['image1'] as String),
            image2: _getFileData(elem['image2'] as String),
            offsetX: elem['offsetX'] as int,
            offsetY: elem['offsetY'] as int);
        var _actual = cleanImage(para.image1, para.image2, para.offsetX, para.offsetY);
        expect(uint8ListEquals(_actual!, _getFileData(elem['expectedOutput'] as String)), true);
      });
    }
  });

  group("visual_cryptography.encodeImagesAsync:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'expectedOutput1' : 'resultKey1.png', 'offsetX' : 0, 'offsetY' : 0, 'scale' : 100, 'pixelSize' : 1, 'image1' : 'source1.png', 'image2' : 'test1_1.png'},
    ];

    for (var elem in _inputsToExpected) {
      test('image1: ${elem['image1']} offsetX: ${elem['offsetX']} offsetY: ${elem['offsetY']}', () async {
        var para = (
            image: _getFileData(elem['image1'] as String),
            keyImage: _getFileData(elem['image2'] as String),
            offsetX: elem['offsetX'] as int,
            offsetY: elem['offsetY'] as int,
            scale: elem['scale'] as int,
            pixelSize: elem['pixelSize'] as int);
        var _actual = await encodeImagesAsync(GCWAsyncExecuterParameters(para));
        expect(uint8ListEquals(_actual!.image1, _getFileData(elem['expectedOutput1'] as String)), true);
      });
    }
  });

  group("visual_cryptography.encode, cleanImage:", () {
    // picture with an irregular pattern
    var source = Image.Image(width: 14, height: 11);
    for (var pixel in source) {
      var value = (pixel.x * pixel.x + 3 * pixel.y * pixel.y + pixel.x * pixel.y) % 7 < 3 ? 0 : 255;
      pixel.setRgb(value, value, value);
    }

    for (var pixelSize in [1, 2, 5]) {
      for (var offset in const [(0, 0), (3, 0), (4, 3), (-3, 2), (-2, -5)]) {
        test('pixelSize: $pixelSize offset: $offset', () async {
          var encoded = (await encodeImagesAsync(GCWAsyncExecuterParameters((
            image: Image.encodePng(source),
            keyImage: null as Uint8List?,
            offsetX: offset.$1,
            offsetY: offset.$2,
            scale: 100,
            pixelSize: pixelSize
          ))))!;
          var actual = Image.decodePng(cleanImage(encoded.image1, encoded.image2!, offset.$1, offset.$2)!)!;

          expect((actual.width, actual.height), (28, 22));
          for (var pixel in source) {
            expect(actual.getPixel(2 * pixel.x, 2 * pixel.y).r, pixel.r, reason: '${pixel.x}, ${pixel.y}');
          }
        });
      }
    }
  });
}
