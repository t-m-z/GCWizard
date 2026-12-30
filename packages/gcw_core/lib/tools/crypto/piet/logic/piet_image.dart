/// Piet-Programme als Bild: Kästchen (Codels) und Farbblöcke.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../../../domain/images/image_file.dart';

const pietWhite = 18;
const pietBlack = 19;

/// Jede andere Farbe. Sie zählt wie Weiß.
const pietOther = 20;

/// 18 Farben, je Farbton hell, mittel, dunkel; dann Weiß und Schwarz.
const pietColors = [
  0xFFC0C0, 0xFF0000, 0xC00000, // Rot
  0xFFFFC0, 0xFFFF00, 0xC0C000, // Gelb
  0xC0FFC0, 0x00FF00, 0x00C000, // Grün
  0xC0FFFF, 0x00FFFF, 0x00C0C0, // Cyan
  0xC0C0FF, 0x0000FF, 0x0000C0, // Blau
  0xFFC0FF, 0xFF00FF, 0xC000C0, // Magenta
  0xFFFFFF, 0x000000,
];

/// Mehr Codels liest das Tool nicht.
const pietCodelLimit = 4000000;

/// Ein Programm: [cells] sind Nummern aus [pietColors], Zeile für Zeile.
typedef PietImage = ({int width, int height, int codel, Uint8List cells});

/// Liest [samples] (drei Werte je Punkt). Mit [codel] 0 gilt die geschätzte
/// Größe eines Codels. `null`, wenn es zu viele Codels wären.
PietImage? readPiet(Samples samples, int codel) {
  final (:width, :height, channels: _, :data) = samples;
  final points = Int32List(width * height);
  for (var i = 0, p = 0; i < points.length; i++, p += 3) {
    points[i] = data[p] << 16 | data[p + 1] << 8 | data[p + 2];
  }
  final size = codel > 0 ? codel : _codelSize(points, width, height);
  final columns = (width / size).ceil(), rows = (height / size).ceil();
  if (columns * rows > pietCodelLimit) return null;
  final numbers = {for (final (i, color) in pietColors.indexed) color: i};
  final cells = Uint8List(columns * rows);
  for (var y = 0, i = 0; y < rows; y++) {
    for (var x = 0; x < columns; x++, i++) {
      cells[i] = numbers[points[y * size * width + x * size]] ?? pietOther;
    }
  }
  return (width: columns, height: rows, codel: size, cells: cells);
}

/// Größter gemeinsamer Teiler der Längen aller Strecken gleicher Farbe,
/// waagerecht und senkrecht.
int _codelSize(Int32List points, int width, int height) {
  var size = 0;
  for (var y = 0; y < height && size != 1; y++) {
    var start = y * width;
    final end = start + width;
    for (var i = start + 1; i <= end; i++) {
      if (i < end && points[i] == points[start]) continue;
      size = size.gcd(i - start);
      start = i;
    }
  }
  for (var x = 0; x < width && size != 1; x++) {
    var start = 0;
    for (var y = 1; y <= height; y++) {
      if (y < height && points[y * width + x] == points[start * width + x]) {
        continue;
      }
      size = size.gcd(y - start);
      start = y;
    }
  }
  return max(1, size);
}

/// Zusammenhängende Codels gleicher Farbe.
final class PietBlocks {
  PietBlocks(this.image)
    : _numbers = Int32List(image.cells.length)
        ..fillRange(0, image.cells.length, -1) {
    final (:width, :height, codel: _, :cells) = image;
    for (var start = 0; start < cells.length; start++) {
      final color = cells[start];
      if (_numbers[start] >= 0 || color >= pietWhite) continue;
      final number = _sizes.length;
      _numbers[start] = number;
      final open = [start];
      final exits = List.filled(8, start);
      var size = 0;
      while (open.isNotEmpty) {
        final cell = open.removeLast();
        final x = cell % width, y = cell ~/ width;
        size++;
        for (var way = 0; way < 8; way++) {
          if (_further(way, x, y, exits[way] % width, exits[way] ~/ width)) {
            exits[way] = cell;
          }
        }
        void visit(int next) {
          if (_numbers[next] >= 0 || cells[next] != color) return;
          _numbers[next] = number;
          open.add(next);
        }

        if (x > 0) visit(cell - 1);
        if (x < width - 1) visit(cell + 1);
        if (y > 0) visit(cell - width);
        if (y < height - 1) visit(cell + width);
      }
      _sizes.add(size);
      _exits.add(exits);
    }
  }

  final PietImage image;
  final Int32List _numbers;
  final _sizes = <int>[];
  final _exits = <List<int>>[];

  /// Zahl der Codels im farbigen Block um [cell].
  int size(int cell) => _sizes[_numbers[cell]];

  /// Das Codel, an dem der Zeiger den farbigen Block um [cell] verlässt.
  /// [direction] 0 bis 3: rechts, unten, links, oben. [chooser] 0: links,
  /// 1: rechts, in Laufrichtung gesehen.
  int exit(int cell, int direction, int chooser) =>
      _exits[_numbers[cell]][direction * 2 + chooser];

  /// Liegt ([x], [y]) weiter in Richtung [way] als ([x0], [y0])?
  static bool _further(int way, int x, int y, int x0, int y0) {
    final (ahead, side) = switch (way ~/ 2) {
      0 => (x - x0, y0 - y),
      1 => (y - y0, x - x0),
      2 => (x0 - x, y - y0),
      _ => (y0 - y, x0 - x),
    };
    return ahead > 0 || ahead == 0 && (way.isEven ? side > 0 : side < 0);
  }
}

/// Ein Programm, das [text] ausgibt: je Zeichen ein Block, der so viele Codels
/// hat wie der Wert des Zeichens, dahinter ein Codel für „ablegen“.
PietImage generatePiet(String text) {
  final codes = text.runes.toList();
  final height = max(5, sqrt(codes.reduce(max)).ceil());
  final width =
      4 + codes.fold<int>(0, (sum, code) => sum + (code / height).ceil() + 1);
  final cells = Uint8List(width * height)
    ..fillRange(0, width * height, pietWhite);
  var hue = 0, light = 1, x = 0;
  for (final code in codes) {
    final columns = (code / height).ceil();
    // Die unvollständige Spalte steht links, damit der Block oben rechts endet.
    final first = code - (columns - 1) * height;
    for (var column = 0; column < columns; column++) {
      for (var y = 0; y < (column == 0 ? first : height); y++) {
        cells[y * width + x + column] = hue * 3 + light;
      }
    }
    x += columns;
    light = (light + 1) % 3; // ablegen
    cells[x++] = hue * 3 + light;
    hue = (hue + 5) % 6; // als Zeichen ausgeben
    light = (light + 2) % 3;
  }
  // Das letzte Codel wird länger, danach folgt ein Block ohne Ausgang.
  final push = cells[x - 1], end = hue * 3 + light;
  cells[x] = cells[x + 1] = push;
  cells[x + 2] = end;
  cells[x + 3] = pietBlack;
  final second = width + x;
  cells[second] = cells[second + 3] = pietBlack;
  cells[second + 1] = cells[second + 2] = end;
  cells[second + width + 1] = cells[second + width + 2] = pietBlack;
  return (width: width, height: height, codel: 1, cells: cells);
}
