part of 'package:gc_wizard/tools/images_and_files/stegano/logic/stegano.dart';

Uint8List _steganoPadKey(String key) {
  var bytes = utf8.encode(key);
  if (bytes.length > 32) {
    throw Exception('cryption_key_length_greater_than_32');
  }
  return Uint8List(32)..setAll(0, bytes);
}

/// 8 bit color values with at least the original channels. A palette is resolved, otherwise the message
/// would change the color numbers.
Image _steganoRawImage(Image image) {
  return image.convert(
      format: Format.uint8,
      numChannels: image.hasPalette ? image.palette!.numChannels : image.numChannels,
      noAnimation: true);
}
