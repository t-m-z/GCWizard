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
  //load image
  var bitmap = readImage(bytes);

  if (bitmap == null) {
    return null;
  }

  //find and decode JABCode in the image
  var result = decodeJABCode(bitmap, _normalDecode);
  if (result.DecodedData?.data == null) {
    // reportError("Decoding JABCode failed");
    return Future.value((Data: null, DecodeStatus: result.Result.toString())); //(symbols[0].module_size + 0.5).toInt();
  }

  //output warning if the code is only partly decoded with COMPATIBLE_DECODE mode
  if(result.Result == ResultDec.PartlyDecodedWithCompatibleDecodeMode) {
    return Future.value((Data: null,
    DecodeStatus: "The code is only partly decoded. Some slave symbols have not been decoded and are ignored."));
    // JAB_REPORT_INFO(("The code is only partly decoded. Some slave symbols have not been decoded and are ignored."));
  }

  return Future.value((Data: String.fromCharCodes(result.DecodedData!.data), DecodeStatus: ''));
}

/// Generating Jab Code
Future<Uint8List?> generateJabCode(String? code, {double border = 10}) async {
  if (code == null || code == "") return null;

  final inputData = _JabData.fromBytes(Uint8List.fromList(code.codeUnits));
  var enc = _createEncode(_defaultColorNumber, _defaultSymbolNumber);
  final result = generateJABCode(enc, inputData);
  //print('Encoding fehlgeschlagen, Fehlercode: $result');
  if (result != ResultEnc.Success) return null;

//print('Erfolgreich kodiert: ${enc.bitmap!.width}x${enc.bitmap!.height} Pixel');

  return _createImage(enc.bitmap!, border);
}

Future<Uint8List?> _createImage(_JabBitmap bitmap, double border) async {
  //if (bitmap == null) return null;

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
  // if (border > 0) {
  // 	data = await addBorder(data, border: border);
  // }
  return Future.value(data);
}

_JabBitmap? readImage(Uint8List image) {
  var _image = Image.decodeImage(image);
  if (_image == null) {
    return null;
  }
  var bitmap = _JabBitmap(
  width: _image.width,
  height: _image.height,
  pixel: _image.getBytes(),
  bitsPerChannel: _image.bitsPerChannel,
  channelCount: _image.numChannels,
  bitsPerPixel: _image.bitsPerChannel * _image.numChannels);

  return bitmap;
}