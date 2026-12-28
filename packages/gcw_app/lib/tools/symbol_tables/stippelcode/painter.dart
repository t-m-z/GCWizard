/// Maler für „Stippelcode“ (TL-53): Die Punktmuster überlappen sich am Rand zu
/// einer Fläche. Jede zweite Reihe läuft gespiegelt von rechts nach links.
library;

import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../../src/views/symbol_painter.dart';
import '../../../src/views/symbol_sheet.dart';

SymbolPainterBuilder createPainter() => const StippelcodePainter();

/// Überlappung, gemessen an den Originalzeichnungen.
const _overlapX = 11.789 / 579.173;
const _overlapY = 131.691 / 950.639;

final class StippelcodePainter extends SymbolSheetPainter {
  const StippelcodePainter();

  @override
  double get columnWidth => 48;

  @override
  SymbolSheet arrange(
    List<ui.Image> images, {
    required int columns,
    required double width,
  }) {
    final symbolWidth = width / (columns - (columns - 1) * _overlapX);
    final symbolHeight = symbolWidth * images.first.height / images.first.width;
    final stepX = symbolWidth * (1 - _overlapX);
    final stepY = symbolHeight * (1 - _overlapY);
    final rows = (images.length / columns).ceil();
    return (
      size: Size(width, symbolHeight + (rows - 1) * stepY),
      paint: (canvas) {
        for (final (i, image) in images.indexed) {
          final row = i ~/ columns;
          final mirrored = row.isOdd;
          canvas.save();
          if (mirrored) {
            canvas
              ..translate(width, 0)
              ..scale(-1, 1);
          }
          paintSymbol(
            canvas,
            image,
            Offset(i % columns * stepX, row * stepY) &
                Size(symbolWidth, symbolHeight),
          );
          canvas.restore();
        }
      },
    );
  }
}
