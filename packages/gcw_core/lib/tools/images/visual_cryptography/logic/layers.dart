/// Visuelle Kryptografie: Folien aus Kästchen erzeugen und übereinanderlegen.
///
/// Jeder Punkt des Bildes wird zu 2 × 2 Kästchen, von denen auf jeder Folie zwei
/// schwarz sind. Bei einem hellen Punkt sind es auf beiden Folien dieselben, bei
/// einem dunklen die anderen: Übereinander sind dann alle vier schwarz.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../../../domain/randomizer/seeded_random.dart';

/// Schwarze (1) und weiße (0) Kästchen, Zeile für Zeile.
final class Layer {
  final int width, height;
  final Uint8List cells;

  Layer(this.width, this.height, [Uint8List? cells])
    : cells = cells ?? Uint8List(width * height);

  bool contains(int x, int y) => x >= 0 && x < width && y >= 0 && y < height;

  /// Außerhalb ist alles weiß.
  int at(int x, int y) => contains(x, y) ? cells[y * width + x] : 0;

  void set(int x, int y, int value) {
    if (contains(x, y)) cells[y * width + x] = value;
  }
}

/// So viele Punkte ist ein Kästchen auf [image] breit und hoch: der größte
/// Abstand, auf dessen Raster fast alle Wechsel zwischen Schwarz und Weiß
/// liegen. `phaseX` und `phaseY` sagen, wo das Raster beginnt.
({int size, int phaseX, int phaseY}) detectCells(Layer image) {
  final Layer(:width, :height, :cells) = image;
  final columns = Uint32List(width + 1), rows = Uint32List(height + 1);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final cell = cells[y * width + x];
      if (x > 0 && cells[y * width + x - 1] != cell) columns[x]++;
      if (y > 0 && cells[(y - 1) * width + x] != cell) rows[y]++;
    }
  }
  int sum(Uint32List counts) => counts.fold(0, (a, b) => a + b);
  final total = (sum(columns), sum(rows));
  if (total.$1 + total.$2 == 0) return (size: 1, phaseX: 0, phaseY: 0);
  // Der Rand zählt mit, sonst wäre das Raster bei wenigen Wechseln beliebig.
  columns[0]++;
  columns[width]++;
  rows[0]++;
  rows[height]++;

  int? phase(Uint32List counts, int total, int size) {
    final sums = List.filled(size, 0);
    for (final (i, count) in counts.indexed) {
      sums[i % size] += count;
    }
    final best = sums.reduce(max);
    return best >= (total + 2) * 0.98 ? sums.indexOf(best) : null;
  }

  for (var size = min(width, height); size > 1; size--) {
    final x = phase(columns, total.$1, size);
    if (x == null) continue;
    final y = phase(rows, total.$2, size);
    if (y != null) return (size: size, phaseX: x, phaseY: y);
  }
  return (size: 1, phaseX: 0, phaseY: 0);
}

/// [image] mit einem Punkt je Kästchen.
Layer reduceToCells(Layer image, ({int size, int phaseX, int phaseY}) grid) {
  final (:size, :phaseX, :phaseY) = grid;
  if (size == 1) return image;
  final left = phaseX == 0 ? 0 : phaseX - size,
      top = phaseY == 0 ? 0 : phaseY - size;
  final width = ((image.width - left) / size).ceil(),
      height = ((image.height - top) / size).ceil();
  final result = Layer(width, height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      result.cells[y * width + x] = image.at(
        (left + x * size + size ~/ 2).clamp(0, image.width - 1),
        (top + y * size + size ~/ 2).clamp(0, image.height - 1),
      );
    }
  }
  return result;
}

/// Beide Folien übereinander, die zweite um ([dx], [dy]) Kästchen verschoben.
Layer stack(Layer first, Layer second, int dx, int dy) {
  final left = min(dx, 0), top = min(dy, 0);
  final result = Layer(
    max(first.width, second.width + dx) - left,
    max(first.height, second.height + dy) - top,
  );
  for (var y = 0; y < result.height; y++) {
    for (var x = 0; x < result.width; x++) {
      result.cells[y * result.width + x] =
          first.at(x + left, y + top) | second.at(x + left - dx, y + top - dy);
    }
  }
  return result;
}

/// Nur wo sich die Folien überdecken, ein Punkt je 2 × 2 Kästchen: schwarz, wenn
/// alle vier schwarz sind. `null`, wenn sie sich nicht überdecken.
Layer? cleaned(Layer first, Layer second, int dx, int dy) {
  final left = max(dx, 0), top = max(dy, 0);
  final width = (min(first.width, second.width + dx) - left) ~/ 2,
      height = (min(first.height, second.height + dy) - top) ~/ 2;
  if (width <= 0 || height <= 0) return null;
  final result = Layer(width, height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      var black = 1;
      for (var i = 0; i < 4; i++) {
        final cellX = left + 2 * x + i % 2, cellY = top + 2 * y + i ~/ 2;
        black &= first.at(cellX, cellY) | second.at(cellX - dx, cellY - dy);
      }
      result.cells[y * width + x] = black;
    }
  }
  return result;
}

/// Alle Möglichkeiten, zwei von vier Kästchen zu schwärzen, als Bits.
const _patterns = [0x3, 0x5, 0x6, 0x9, 0xA, 0xC];

void _paint(Layer layer, int x, int y, int pattern) {
  for (var i = 0; i < 4; i++) {
    layer.set(x + i % 2, y + i ~/ 2, pattern >> i & 1);
  }
}

/// Zwei Folien zu [image]. Um ([dx], [dy]) verschoben, zeigt die zweite über der
/// ersten das Bild.
(Layer, Layer) split(Layer image, int dx, int dy, SeededRandom random) {
  final width = image.width * 2 + dx.abs(),
      height = image.height * 2 + dy.abs();
  final first = Layer(width, height), second = Layer(width, height);
  final marginX = (dx.abs() + 1) ~/ 2, marginY = (dy.abs() + 1) ~/ 2;
  // Auch neben dem Bild sind die Folien voller Kästchen.
  for (var y = -marginY; y < image.height + marginY; y++) {
    for (var x = -marginX; x < image.width + marginX; x++) {
      final pattern = _patterns[random.nextInt(6)];
      _paint(first, 2 * x + max(dx, 0), 2 * y + max(dy, 0), pattern);
      _paint(
        second,
        2 * x - min(dx, 0),
        2 * y - min(dy, 0),
        image.at(x, y) == 1 ? 0xF ^ pattern : pattern,
      );
    }
  }
  return (first, second);
}

/// Die erste Folie zu [image], wenn [key] die zweite sein soll. [image] ist halb
/// so groß wie [key].
Layer splitWithKey(
  Layer image,
  Layer key,
  int dx,
  int dy,
  SeededRandom random,
) {
  final result = Layer(image.width * 2, image.height * 2);
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      _paint(result, 2 * x, 2 * y, _patterns[random.nextInt(6)]);
    }
  }
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      var pattern = 0;
      for (var i = 0; i < 4; i++) {
        pattern |= key.at(2 * x + i % 2, 2 * y + i ~/ 2) << i;
      }
      // Verschoben bleibt das Bild an seinem Platz auf der ersten Folie.
      final black = image.at(x + (dx / 2).floor(), y + (dy / 2).floor()) == 1;
      _paint(result, 2 * x + dx, 2 * y + dy, black ? 0xF ^ pattern : pattern);
    }
  }
  return result;
}
