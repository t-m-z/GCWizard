// ported from https://github.com/jabcode/jabcode

import 'dart:math';
import 'dart:typed_data';

import 'package:gc_wizard/utils/file_utils/file_utils.dart';
import 'package:image/image.dart' as Image;

part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jab_types.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/pseudo_random.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/interleave.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/ldpc.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/encoder_tables.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/mask.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/encoder.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/transform.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/sample.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/binarizer.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/decoder_tables.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/decoder.dart';
part 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/detector.dart';

Future<({String? Data, String? DecodeStatus})?> scanBytes(Uint8List bytes) async {
  var bitmap = readImage(bytes);

  if(bitmap == null) {
    return null;
  }

  //find and decode JABCode in the image
  var result = decodeJABCode(bitmap, _DecodeMode.Normal);
  if (result.DecodedData?.data == null) {
    var result1 = decodeJABCode(bitmap, _DecodeMode.Compatible);
    if (result1.DecodedData?.data == null) {
      result = result1;
    }
  }
  if (result.DecodedData?.data == null) {
    // reportError("Decoding JABCode failed");
    return Future.value((Data: null, DecodeStatus: result.Result.toString()));
  }

  //output warning if the code is only partly decoded with COMPATIBLE_DECODE mode
  if(result.Result == DecodeResult.PartlyDecodedWithCompatibleDecodeMode) {
    return Future.value((Data: null,
    DecodeStatus: "The code is only partly decoded. Some slave symbols have not been decoded and are ignored."));
  }

  return Future.value((Data: String.fromCharCodes(result.DecodedData!.data), DecodeStatus: ''));
}

/// Generating Jab Code
Future<Uint8List?> generateJabCode(String? code, {double border = 10}) async {
  if (code == null || code == "") return null;

  final inputData = _JabData.fromBytes(Uint8List.fromList(code.codeUnits));
  var enc = _createEncode(_defaultColorNumber, _defaultSymbolNumber);
  final result = generateJABCode(enc, inputData);
  if (result != _EncodeResult.Success) return null;

  return _createImage(enc.bitmap!, border);
}

Future<Uint8List?> _createImage(_JabBitmap bitmap, double border) async {
  final image = Image.Image(width: bitmap.width, height: bitmap.height);
  final bytesPerPixel = bitmap.bitsPerPixel ~/ 8;
  for (int y = 0; y < bitmap.height; y++) {
    for (int x = 0; x < bitmap.width; x++) {
      final o = (y * bitmap.width + x) * bytesPerPixel;
      image.setPixelRgba(
        x,
        y,
        bitmap.pixel[o],
        bitmap.pixel[o + 1],
        bitmap.pixel[o + 2],
        bitmap.pixel[o + 3],
      );
    }
  }

  var data = encodeTrimmedPng(image);

  return Future.value(data);
}

_JabBitmap? readImage(Uint8List image) {
  var _image = Image.decodeImage(image);
  if (_image == null) {
    return null;
  }
  if (_image.data!.numChannels != 4) {
    _image = _image.convert(numChannels: 4);
  }

  var bitmap = _JabBitmap(
    width: _image.data!.width,
    height: _image.data!.height,
    pixel: _image.data!.getBytes(),
    bitsPerChannel: _image.data!.bitsPerChannel,
    channelCount: _image.data!.numChannels,
    bitsPerPixel: _image.data!.bitsPerChannel * _image.data!.numChannels
  );

  return bitmap;
}