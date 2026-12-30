/// JAB Code in Bildern jeder Größe finden.
library;

import 'dart:typed_data';

import '../../../../domain/images/image_file.dart';
import '../../../../src/run_contract.dart';
import 'jab_code.dart';

/// Längste Seite der Versuche mit großen Bildern: erst schnell, dann genau.
const _sizes = [1600, 3200];

/// Bis zu dieser Seite wird ein Bild auch vergrößert versucht: Felder unter drei
/// Punkten findet das Verfahren nicht.
const _small = 700;

/// Der JAB Code in [image]. Ein vollständiger geht vor; `null` ohne Treffer.
Future<JabContent?> readJabCode(Picture image, RunContext ctx) async {
  final longest = image.width > image.height ? image.width : image.height;
  final tries = <Samples Function()>[
    () => imageSamples(fitImage(image, _sizes.first), channels: 4),
    if (longest > _sizes.first)
      () => imageSamples(fitImage(image, _sizes.last), channels: 4),
    if (longest <= _small)
      for (final factor in [2, 3, 4])
        () => _enlarged(imageSamples(image, channels: 4), factor),
  ];
  JabContent? partial;
  for (final (i, picture) in tries.indexed) {
    ctx.progress(i, tries.length);
    await ctx.checkpoint();
    final content = _read(picture());
    if (content == null) continue;
    if (content.complete) return content;
    partial ??= content;
  }
  return partial;
}

/// An Zufallsmustern scheitert das Verfahren auch mit Ausnahmen.
JabContent? _read(Samples picture) {
  final (:width, :height, channels: _, data: colors) = picture;
  for (var i = 0; i < colors.length; i += 4) {
    final alpha = colors[i + 3];
    if (alpha == 255) continue;
    for (var c = i; c < i + 3; c++) {
      colors[c] = 255 - (255 - colors[c]) * alpha ~/ 255;
    }
  }
  try {
    return jabDecode(width, height, colors);
  } on Object {
    return null;
  }
}

Samples _enlarged(Samples picture, int factor) {
  final width = picture.width * factor, height = picture.height * factor;
  final data = Uint8List(width * height * 4);
  var to = 0;
  for (var y = 0; y < height; y++) {
    final row = y ~/ factor * picture.width;
    for (var x = 0; x < width; x++) {
      final from = (row + x ~/ factor) * 4;
      for (var c = 0; c < 4; c++) {
        data[to++] = picture.data[from + c];
      }
    }
  }
  return (width: width, height: height, channels: 4, data: data);
}
