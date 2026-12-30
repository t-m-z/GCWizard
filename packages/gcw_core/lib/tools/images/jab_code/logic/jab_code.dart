/// JAB Code (ISO/IEC 23634), ein farbiger Matrixcode. Portiert von
/// https://github.com/jabcode/jabcode.
library;

import 'dart:math';
import 'dart:typed_data';

part 'binarizer.dart';
part 'decoder.dart';
part 'decoder_tables.dart';
part 'detector.dart';
part 'encoder.dart';
part 'encoder_tables.dart';
part 'interleave.dart';
part 'jab_types.dart';
part 'ldpc.dart';
part 'mask.dart';
part 'pseudo_random.dart';
part 'sample.dart';
part 'transform.dart';

/// Ein JAB Code: Farbe je Feld, Zeile für Zeile, und die Farben als 0xRRGGBB.
/// Die erste ist Weiß für alles neben den Symbolen.
typedef JabModules = ({
  int width,
  int height,
  List<int> modules,
  List<int> colors,
});

/// Lage und Größe eines Teilsymbols: Stelle um das Hauptsymbol (0) und Versionen
/// (1 bis 32) in beiden Richtungen.
typedef JabSymbolShape = ({int position, int versionX, int versionY});

/// Kodiert [bytes] mit [colors] (4 oder 8) Farben und Fehlerkorrektur [level]
/// (0 bis 10). `null`, wenn sie nicht passen.
///
/// Ohne [shapes] entsteht ein Symbol in der kleinsten passenden Größe.
JabModules? jabEncode(
  Uint8List bytes, {
  required int colors,
  required int level,
  List<JabSymbolShape> shapes = const [],
}) {
  final encode = _createEncode(colors, max(shapes.length, 1), level);
  for (final (i, (:position, :versionX, :versionY)) in shapes.indexed) {
    encode.symbolPositions[i] = position;
    encode.symbolVersions[i] = _JabVector2d(versionX, versionY);
  }
  final result = generateJABCode(encode, _JabData.fromBytes(bytes));
  if (result != _EncodeResult.success) return null;
  final palette = encode.palette!;
  return (
    width: encode.size.x,
    height: encode.size.y,
    modules: [for (final module in encode.modules) module + 1],
    colors: [
      0xFFFFFF,
      for (var i = 0; i < palette.length; i += 3)
        palette[i] << 16 | palette[i + 1] << 8 | palette[i + 2],
    ],
  );
}

/// Gelesene Bytes. [complete] ist `false`, wenn Teilsymbole fehlen oder der Code
/// Zeichen ankündigt, die das Verfahren nicht kennt.
typedef JabContent = ({Uint8List bytes, bool complete});

/// Liest den JAB Code in einem Bild mit vier Kanälen (RGBA) in [pixels];
/// [pixels] wird dabei verändert. `null`, wenn keiner lesbar ist.
JabContent? jabDecode(int width, int height, Uint8List pixels) {
  final bitmap = _JabBitmap(width: width, height: height, pixel: pixels);
  final (:decodedData, :result) = _decodeJABCodeEx(
    bitmap,
    _DecodeMode.compatible,
    _maxSymbolNumber,
  );
  if (decodedData == null || decodedData.length == 0) return null;
  return (
    bytes: decodedData.data,
    complete:
        result != DecodeResult.partlyDecodedWithCompatibleDecodeMode &&
        !decodedData.cut,
  );
}
