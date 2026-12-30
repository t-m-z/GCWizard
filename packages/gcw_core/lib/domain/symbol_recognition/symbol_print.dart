/// „Fingerabdruck“ eines Zeichens, um ähnliche Zeichen zu finden.
library;

import 'dart:math';
import 'dart:typed_data';

import 'symbol_split.dart';

/// Das Zeichen in 8 mal 8 Kästchen, jedes mit seiner mittleren Helligkeit in 16
/// Stufen, dazu das Seitenverhältnis.
///
/// Die alte App merkte sich nur, ob ein Kästchen heller ist als der
/// Durchschnitt. Damit sind ein Quadrat mit und ohne Punkt in der Mitte gleich.
final class SymbolPrint {
  /// Eine Hexziffer je Kästchen, `f` ist weiß.
  final String cells;

  /// Breite durch Höhe.
  final double shape;

  /// Abweichung jedes Kästchens vom Durchschnitt, so verkleinert, dass die
  /// Summe aller Produkte höchstens 1 ist.
  final Float64List _values;
  final double _rest;

  SymbolPrint._(this.cells, this.shape, this._values, this._rest);

  /// Eine gleichmäßige Fläche weicht nirgends ab. Dieser Anteil sorgt dafür,
  /// dass sie sich selbst trotzdem gleicht.
  static const _flat = 8.0;

  factory SymbolPrint(String cells, double shape) {
    final values = Float64List.fromList([
      for (final unit in cells.codeUnits)
        // `0` bis `9` oder `a` bis `f`
        (unit < 0x3A ? unit - 0x30 : unit - 0x57).toDouble(),
    ]);
    final average = values.reduce((a, b) => a + b) / 64;
    var sum = _flat;
    for (var i = 0; i < 64; i++) {
      values[i] -= average;
      sum += values[i] * values[i];
    }
    final length = sqrt(sum);
    for (var i = 0; i < 64; i++) {
      values[i] /= length;
    }
    return SymbolPrint._(cells, shape, values, sqrt(_flat) / length);
  }

  factory SymbolPrint.of(Brightness picture, SymbolBox box) => SymbolPrint(
    [
      for (var y = 0; y < 8; y++)
        for (var x = 0; x < 8; x++)
          (_cell(picture, box, x, y) / 17).round().toRadixString(16),
    ].join(),
    box.width / box.height,
  );

  /// Übereinstimmung in Prozent, höchstens 100: die Korrelation der Kästchen.
  /// Ein anderes Seitenverhältnis kostet Punkte, denn im Raster sind ein Punkt
  /// und ein Strich gleich.
  double similarity(SymbolPrint other) {
    var sum = _rest * other._rest;
    for (var i = 0; i < 64; i++) {
      sum += _values[i] * other._values[i];
    }
    // Gleiche Zeichen ergeben genau 100, trotz Rundung.
    return min(100, sum * 100 + 1e-6) - 20 * log(shape / other.shape).abs();
  }
}

/// Mittlere Helligkeit im Kästchen [x], [y] von 8 mal 8.
double _cell(Brightness picture, SymbolBox box, int x, int y) {
  final left = box.left + x * box.width ~/ 8;
  final right = max(left + 1, box.left + (x + 1) * box.width ~/ 8);
  final top = box.top + y * box.height ~/ 8;
  final bottom = max(top + 1, box.top + (y + 1) * box.height ~/ 8);
  var sum = 0;
  for (var row = top; row < bottom; row++) {
    for (var column = left; column < right; column++) {
      sum += picture.values[row * picture.width + column];
    }
  }
  return sum / ((right - left) * (bottom - top));
}
