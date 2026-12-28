/// Maler für „Color Tokki“ (TL-53): Je vier Buchstaben bilden ein Quadrat und
/// sind abwechselnd gedreht, sodass ein gewebtes Muster entsteht.
library;

import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../../src/views/symbol_painter.dart';
import '../../../src/views/symbol_sheet.dart';

SymbolPainterBuilder createPainter() => const ColorTokkiPainter();

final class ColorTokkiPainter extends SymbolSheetPainter {
  const ColorTokkiPainter();

  @override
  bool get ownImages => true;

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
    final tile = width / columns;
    final side = tile / 2;
    final rows = (images.length / 4 / columns).ceil();
    // Erst die linke Spalte von oben nach unten, dann die rechte.
    const places = [
      (Offset.zero, 90.0),
      (Offset(0, 1), 0.0),
      (Offset(1, 0), 0.0),
      (Offset(1, 1), 90.0),
    ];
    return (
      size: Size(width, rows * tile),
      paint: (canvas) {
        for (final (i, image) in images.indexed) {
          final column = i ~/ 4 % columns;
          final row = i ~/ 4 ~/ columns;
          final (place, degrees) = places[i % 4];
          final origin = Offset(column * tile, row * tile) + place * side;
          paintTurned(canvas, image, origin & Size.square(side), degrees);
        }
      },
    );
  }
}
