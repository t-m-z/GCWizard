/// Autostereogramme erzeugen, nach „HoropticStereogram“ aus
/// https://github.com/machinewrapped/StereogrammerOS.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../../../src/run_contract.dart';

/// Breite des Musters und Abstand der Augen in Punkten.
const patternWidth = 128;
const minGenerateWidth = 3 * patternWidth;

/// Gerechnet wird mit doppelter Breite, das macht die Tiefe feiner.
const _separation = 2 * patternWidth;
const _fieldDepth = 0.33333;

/// Farbwerte (Rot, Grün, Blau) des Stereogramms. [depth] ist je Punkt 0
/// (hinten) bis 255 (vorn), [texture] das Muster in Rot, Grün, Blau.
Future<Uint8List> generate(
  int width,
  int height,
  Uint8List depth,
  ({int width, int height, Uint8List data}) texture,
  RunContext ctx,
) async {
  final wide = width * 2, middle = width;
  final textureHeight = max(1, patternWidth * texture.height ~/ texture.width);
  final textureX = [
    for (var x = 0; x < _separation; x++) x * texture.width ~/ _separation,
  ];
  // Der Horopter: Punkte, die beide Augen in gleicher Tiefe sehen.
  const distance = 20 * _separation;
  final curve = Float64List(wide);
  for (var x = 0; x < wide; x++) {
    final side = x - middle;
    // Sehr breite Bilder reichen über den Kreis hinaus.
    final square = max(0, distance * distance - side * side);
    curve[x] = (1 - sqrt(square) / distance) / _fieldDepth;
  }
  // Von der Mitte abwechselnd nach außen.
  final order = [
    for (var i = 0; i < wide; i++)
      i.isEven ? middle + i ~/ 2 : middle - 1 - i ~/ 2,
  ];
  final same = Int32List(wide), result = Uint8List(width * height * 3);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < wide; x++) {
      same[x] = x;
    }
    for (final x in order) {
      final near = depth[y * width + (x >> 1)] / 255;
      final z = (near - curve[x]).clamp(0.0, 1.0) * _fieldDepth;
      final gap = ((1 - z) * (2 * _separation) / (2 - z)).round();
      final left = x - gap / 2, right = left.toInt() + gap;
      if (left <= -1 || right >= wide) continue;
      // Der äußere Punkt bekommt die Farbe des inneren.
      final l = left.toInt();
      final leftIsOuter = (middle - l).abs() > (middle - right).abs();
      final outer = leftIsOuter ? l : right;
      var inner = leftIsOuter ? right : l;
      while (same[inner] != inner) {
        inner = same[inner];
      }
      same[outer] = inner;
    }
    final row = (y % textureHeight) * texture.height ~/ textureHeight;
    for (var x = 0; x < width; x++) {
      var from = 2 * x;
      while (same[from] != from) {
        from = same[from];
      }
      final source =
          (row * texture.width + textureX[(from + middle) % _separation]) * 3;
      final target = (y * width + x) * 3;
      for (var c = 0; c < 3; c++) {
        result[target + c] = texture.data[source + c];
      }
    }
    if (y % 32 == 0) {
      ctx.progress(y, height);
      await ctx.checkpoint();
    }
  }
  return result;
}
