/// Maler für „Color Honey“ (TL-53): Je vier Buchstaben greifen als Waben
/// ineinander; die Reihen rücken um eine halbe Kante zusammen.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../../src/views/symbol_painter.dart';
import '../../../src/views/symbol_sheet.dart';

SymbolPainterBuilder createPainter() => const ColorHoneyPainter();

final class ColorHoneyPainter extends SymbolSheetPainter {
  const ColorHoneyPainter();

  @override
  double get columnWidth => 96;

  @override
  int get symbolsPerTile => 4;

  @override
  SymbolSheet arrange(
    List<ui.Image> images, {
    required int columns,
    required double width,
  }) {
    // Der vierte Buchstabe ragt eine halbe Kachel nach rechts hinaus.
    final tile = width / (columns + 0.5);
    final edge = tile / math.sqrt(3); // Kantenlänge einer Wabe
    final tileHeight = 2.5 * edge;
    final rows = (images.length / 4 / columns).ceil();
    // Mitte in der Kachel und Drehung der vier Buchstaben.
    final places = [
      (Offset(tile / 4, tileHeight / 2), 30.0),
      (Offset(tile / 2, 2 * edge), 90.0),
      (Offset(tile * 3 / 4, tileHeight / 2), -30.0),
      (Offset(tile, edge / 2), 90.0),
    ];
    return (
      size: Size(width, rows * tileHeight - (rows - 1) * edge / 2),
      paint: (canvas) {
        for (final (i, image) in images.indexed) {
          final column = i ~/ 4 % columns;
          final row = i ~/ 4 ~/ columns;
          final (center, degrees) = places[i % 4];
          final origin = Offset(column * tile, row * (tileHeight - edge / 2));
          paintTurned(
            canvas,
            image,
            Rect.fromCircle(center: origin + center, radius: tile / 2),
            degrees,
          );
        }
      },
    );
  }
}
