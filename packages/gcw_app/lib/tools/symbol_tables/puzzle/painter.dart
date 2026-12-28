/// Maler für „Puzzle Code“ (TL-53): Die Teile liegen lückenlos aneinander. Ihre
/// Bilder zeigen nur die rechte und untere Kante, deshalb kommen der linke und
/// der obere Rand hier dazu.
library;

import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../../src/views/symbol_painter.dart';
import '../../../src/views/symbol_sheet.dart';

SymbolPainterBuilder createPainter() => const PuzzlePainter();

/// Maße der Bilder: 150 Pixel Kante, 30 Pixel Versatz, 3 Pixel Strichstärke.
const _shiftRatio = 30 / 150;
const _lineRatio = 3 / 150;

final class PuzzlePainter extends SymbolSheetPainter {
  const PuzzlePainter();

  @override
  bool get ownImages => true;

  @override
  double get columnWidth => 64;

  @override
  SymbolSheet arrange(
    List<ui.Image> images, {
    required int columns,
    required double width,
  }) {
    final side = width / (columns + _shiftRatio);
    final rows = (images.length / columns).ceil();
    return (
      size: Size(width, side * (rows + _shiftRatio)),
      paint: (canvas) {
        final shift = side * _shiftRatio;
        for (final (i, image) in images.indexed) {
          final corner = Offset(i % columns * side, i ~/ columns * side);
          paintSymbol(
            canvas,
            image,
            corner + Offset(shift, shift) & Size.square(side),
          );
        }
        _border(canvas, images.length, columns, rows, side);
      },
    );
  }

  static void _border(
    Canvas canvas,
    int count,
    int columns,
    int rows,
    double side,
  ) {
    final shift = side * _shiftRatio;
    final line = side * _lineRatio;
    final right = columns * side;
    final bottom = rows * side;
    final black = Paint()
      ..color = const Color(0xFF000000)
      ..strokeWidth = line;

    canvas
      ..drawLine(Offset(line / 2, 0), Offset(line / 2, bottom), black)
      ..drawLine(
        Offset(0, line / 2),
        Offset(rows > 1 ? right : count * side, line / 2),
        black,
      );
    // Anschlüsse vom Rand zu den um [shift] versetzten Bildern.
    for (var row = 0; row <= rows; row++) {
      final y = row * side - line / 2;
      canvas.drawLine(Offset(0, y), Offset(shift, y), black);
    }
    for (var column = 0; column <= columns; column++) {
      final x = column * side - line / 2;
      canvas.drawLine(Offset(x, 0), Offset(x, shift), black);
    }

    // Überstehende Linienenden am rechten und unteren Rand entfernen.
    final white = Paint()..color = const Color(0xFFFFFFFF);
    void clear(double x, double y, Size size) =>
        canvas.drawRect(Offset(x, y) & size, white);
    final horizontal = Size(shift, 4 * line);
    final vertical = Size(4 * line, shift);
    for (var row = 0; row <= rows; row++) {
      clear(right, row * side - 2 * line, horizontal);
    }
    for (var column = 0; column <= columns; column++) {
      clear(column * side - 2 * line, bottom, vertical);
    }
    // Ist die letzte Reihe kürzer, endet das Puzzle dort schon weiter links.
    final missing = columns * rows - count;
    if (missing == 0) return;
    clear((columns - missing) * side, bottom - 2 * line, horizontal);
    for (var column = columns - missing + 1; column <= columns; column++) {
      clear(column * side - 2 * line, bottom - side, vertical);
    }
  }
}
