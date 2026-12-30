part of 'package:gc_wizard/tools/images_and_files/stegano/logic/stegano.dart';

int _encodeOnePixel(int pixel, int msg) {
  if (msg != 1 && msg != 0) {
    throw FlutterError('msg_encode_bit_more_than_1_bit');
  }
  int lastBitMask = 254;
  int encoded = (pixel & lastBitMask) | msg;
  return encoded;
}

Uint8List? _encodeSteganoMessageIntoImage(_SteganoEncodeRequest req) {
  Image? origin = decodeImage(req.imageData);
  if (origin == null) return null;
  origin = _steganoRawImage(origin);
  Uint8List img = origin.getBytes();
  String msg = req.message;
  String? token = req.key;
  if (req.canEncrypt()) {
    crypto.Key key = crypto.Key(_steganoPadKey(token!));
    crypto.IV iv = crypto.IV.allZerosOfLength(16);
    crypto.Encrypter encrypter = crypto.Encrypter(crypto.AES(key));
    crypto.Encrypted encrypted = encrypter.encrypt(msg, iv: iv);
    msg = encrypted.base64;
  }

  // 8 - 1 byte = 8 bit
  // one byte per character if possible, otherwise UTF-8
  Uint8List byteData =
      Uint8List.fromList(msg.codeUnits.every((unit) => unit < 256) ? msg.codeUnits : utf8.encode(msg));

  if (img.length < byteData.length * 8) {
    throw FlutterError('image_capacity_not_enough');
  }

  Uint8List expanded = Uint8List(byteData.length * 8);
  for (int i = 0; i < byteData.length; ++i) {
    int msgByte = byteData[i];
    for (int j = 0; j < 8; ++j) {
      int lastBit = msgByte & 1;
      expanded[i * 8 + (8 - j - 1)] = lastBit;
      msgByte = msgByte >> 1;
    }
  }

  Uint8List encodedImg = img;
  for (int i = 0; i < img.length; ++i) {
    if (i < expanded.length) {
      encodedImg[i] = _encodeOnePixel(img[i], expanded[i]);
    } else {
      const int lastBitMask = 254;
      encodedImg[i] = img[i] & lastBitMask;
    }
  }
  Image editableImage = Image.fromBytes(
      width: origin.width,
      height: origin.height,
      bytes: encodedImg.buffer,
      bytesOffset: encodedImg.offsetInBytes,
      numChannels: origin.numChannels);
  Uint8List data = Uint8List.fromList(encodeTrimmedPng(editableImage));
  return data;
}

Future<Uint8List?> _encodeSteganoMessageIntoImageAsync(_SteganoEncodeRequest req) async {
  return compute(_encodeSteganoMessageIntoImage, req);
}
