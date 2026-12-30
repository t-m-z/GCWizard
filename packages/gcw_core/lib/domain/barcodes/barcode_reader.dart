/// QR-Codes und Strichcodes aus Bildern lesen. Einzige Datei, die das Paket
/// `zxing_lib` kennt (Wrapper-Pflicht, Q4).
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:zxing_lib/aztec.dart';
import 'package:zxing_lib/common.dart';
import 'package:zxing_lib/datamatrix.dart' show DataMatrixReader;
import 'package:zxing_lib/multi.dart';
import 'package:zxing_lib/oned.dart';
import 'package:zxing_lib/pdf417.dart';
import 'package:zxing_lib/zxing.dart';

import '../../src/run_contract.dart';
import '../images/image_file.dart';

/// Ein gefundener Code: Art, zum Beispiel `QR-Code`, und Inhalt.
typedef Barcode = ({String type, String text});

/// Längste Seite der Versuche. Klein geht schnell und glättet Fotos, groß findet
/// kleine Codes.
const _sizes = [800, 1600];

/// Bilder mit kürzeren Seiten werden vergrößert.
const _small = 400;

const _names = {
  BarcodeFormat.aztec: 'Aztec',
  BarcodeFormat.codabar: 'Codabar',
  BarcodeFormat.code39: 'Code 39',
  BarcodeFormat.code93: 'Code 93',
  BarcodeFormat.code128: 'Code 128',
  BarcodeFormat.dataMatrix: 'Data Matrix',
  BarcodeFormat.ean8: 'EAN-8',
  BarcodeFormat.ean13: 'EAN-13',
  BarcodeFormat.itf: 'ITF',
  BarcodeFormat.pdf417: 'PDF417',
  BarcodeFormat.qrCode: 'QR-Code',
  BarcodeFormat.rss14: 'GS1 DataBar',
  BarcodeFormat.rssExpanded: 'GS1 DataBar Expanded',
  BarcodeFormat.upcA: 'UPC-A',
  BarcodeFormat.upcE: 'UPC-E',
};

/// Alle Codes in [image]. Leer, wenn keiner lesbar ist.
///
/// Geordnet nach Aussicht: erst kleine Bilder und Quadratcodes, zuletzt
/// gedrehte Strichcodes. Der erste Versuch mit Treffern gilt.
Future<List<Barcode>> readBarcodes(Picture image, RunContext ctx) async {
  final pictures = <Samples>[];
  for (final size in _sizes) {
    final fitted = imageSamples(fitImage(image, size), channels: 4);
    if (pictures.isEmpty || pictures.last.width != fitted.width) {
      pictures.add(fitted);
    }
    await ctx.checkpoint();
  }
  final steps = [
    for (final picture in pictures)
      for (final inverted in [false, true]) (picture, inverted),
  ];
  for (final (i, (picture, inverted)) in steps.indexed) {
    ctx.progress(i, steps.length);
    var gray = _gray(picture, inverted: inverted);
    if (max(gray.width, gray.height) < _small) gray = _enlarged(gray);
    for (final read in [_squares, _lines]) {
      for (final sharp in [false, true]) {
        await ctx.checkpoint();
        final found = read(gray, sharp);
        if (found.isNotEmpty) return found;
      }
    }
  }
  return const [];
}

/// Alle Codes in einer Zeichnung aus [width] Feldern je Zeile. Anders als bei
/// einem Foto sind die Felder scharf, darum genügt ein Versuch je Farbe.
Future<List<Barcode>> readBarcodeCells(
  List<bool> dark,
  int width,
  RunContext ctx,
) async {
  final height = dark.length ~/ width;
  // Der kleinste QR-Code hat 21 Felder, der kleinste Data Matrix 10, ein
  // Strichcode eine Zeile.
  if (width < 10 && height < 10) return const [];
  final striped = _striped(dark, width, height);
  for (final inverted in [false, true]) {
    final gray = _cells(dark, width, height, inverted: inverted);
    for (final read in [_squares, if (striped) _lines]) {
      await ctx.checkpoint();
      final found = read(gray, true);
      if (found.isNotEmpty) return found;
    }
  }
  return const [];
}

/// Sind die meisten Zeilen oder die meisten Spalten gleich? Einfarbige zählen
/// nicht. In anderen Bildern fände die Suche nach Strichcodes fast immer etwas,
/// weil mehrere Arten keine oder kaum Prüfziffern haben.
bool _striped(List<bool> dark, int width, int height) {
  bool mostlySame(int lines, int length, bool Function(int line, int i) at) {
    final counts = <String, int>{};
    for (var line = 0; line < lines; line++) {
      final text = [for (var i = 0; i < length; i++) at(line, i) ? '1' : '0']
          .join();
      if (!text.contains('1') || !text.contains('0')) continue;
      counts[text] = (counts[text] ?? 0) + 1;
    }
    final total = counts.values.fold(0, (sum, count) => sum + count);
    return counts.values.any((count) => count * 2 > total);
  }

  return mostlySame(height, width, (y, x) => dark[y * width + x]) ||
      mostlySame(width, height, (x, y) => dark[y * width + x]);
}

/// Felder als Bild mit hellem Rand, den die Leser um jeden Code erwarten.
_Gray _cells(List<bool> dark, int width, int height, {required bool inverted}) {
  final scale = (_sizes.first ~/ max(width, height)).clamp(1, 4);
  final border = 10 * scale;
  final columns = width * scale + 2 * border;
  final rows = height * scale + 2 * border;
  final data = Uint8List(columns * rows)..fillRange(0, columns * rows, 255);
  for (var y = 0; y < height * scale; y++) {
    final row = (y + border) * columns + border, from = y ~/ scale * width;
    for (var x = 0; x < width * scale; x++) {
      if (dark[from + x ~/ scale] != inverted) data[row + x] = 0;
    }
  }
  return (width: columns, height: rows, data: data);
}

typedef _Gray = ({int width, int height, Uint8List data});

/// Helligkeit je Punkt; Durchsichtiges zählt als weiß.
_Gray _gray(Samples picture, {required bool inverted}) {
  final (:width, :height, channels: _, data: colors) = picture;
  final data = Uint8List(width * height);
  for (var i = 0; i < data.length; i++) {
    final p = i * 4;
    final light = (colors[p] + 2 * colors[p + 1] + colors[p + 2]) ~/ 4;
    final value = 255 - (255 - light) * colors[p + 3] ~/ 255;
    data[i] = inverted ? 255 - value : value;
  }
  return (width: width, height: height, data: data);
}

/// Vierfach vergrößert: Felder von ein oder zwei Punkten sind sonst zu klein.
_Gray _enlarged(_Gray gray) {
  const factor = 4;
  final width = gray.width * factor, height = gray.height * factor;
  final data = Uint8List(width * height);
  for (var y = 0; y < height; y++) {
    final row = y ~/ factor * gray.width;
    for (var x = 0; x < width; x++) {
      data[y * width + x] = gray.data[row + x ~/ factor];
    }
  }
  return (width: width, height: height, data: data);
}

/// Um 90 Grad gedreht, für senkrechte Strichcodes.
_Gray _turned(_Gray gray) {
  final (:width, :height, :data) = gray;
  final turned = Uint8List(data.length);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      turned[x * height + height - 1 - y] = data[y * width + x];
    }
  }
  return (width: height, height: width, data: turned);
}

/// [sharp]: eine Schwelle für das ganze Bild statt je Umgebung. Das liest
/// gezeichnete Codes mit sehr großen oder sehr kleinen Feldern besser.
BinaryBitmap _bitmap(_Gray gray, bool sharp) {
  final source = RGBLuminanceSource.orig(gray.width, gray.height, gray.data);
  return BinaryBitmap(
    sharp ? GlobalHistogramBinarizer(source) : HybridBinarizer(source),
  );
}

const _hints = DecodeHint(tryHarder: true);

List<Barcode> _squares(_Gray gray, bool sharp) {
  final bitmap = _bitmap(gray, sharp);
  return _unique([
    ..._try(() => QRCodeMultiReader().decodeMultiple(bitmap, _hints)),
    // Diese beiden suchen von der Bildmitte aus, darum auch in Ausschnitten.
    for (final part in _parts(bitmap))
      for (final reader in [DataMatrixReader(), AztecReader()])
        ..._try(() => [reader.decode(part, _hints)]),
    ..._try(() => PDF417Reader().decodeMultiple(bitmap, _hints)),
  ]);
}

/// Das ganze Bild und neun überlappende Ausschnitte von halber Größe.
Iterable<BinaryBitmap> _parts(BinaryBitmap bitmap) sync* {
  yield bitmap;
  final width = bitmap.width ~/ 2, height = bitmap.height ~/ 2;
  if (width < 100 || height < 100) return;
  for (var y = 0; y < 3; y++) {
    for (var x = 0; x < 3; x++) {
      yield bitmap.crop(x * width ~/ 2, y * height ~/ 2, width, height);
    }
  }
}

List<Barcode> _lines(_Gray gray, bool sharp) {
  for (final picture in [gray, _turned(gray)]) {
    final found = _unique(
      _try(
        () =>
            GenericMultipleBarcodeReader(MultiFormatOneDReader(_hints))
                .decodeMultiple(_bitmap(picture, sharp), _hints),
      ),
    );
    if (found.isNotEmpty) return found;
  }
  return const [];
}

/// Nichts gefunden meldet das Paket als Ausnahme; an Zufallsmustern scheitert es
/// auch mit anderen Fehlern.
List<Result> _try(List<Result> Function() read) {
  try {
    return read();
  } on Object {
    return const [];
  }
}

List<Barcode> _unique(List<Result> results) => {
  for (final result in results)
    if (result.text.isNotEmpty)
      (type: _names[result.barcodeFormat] ?? '', text: result.text),
}.toList();
