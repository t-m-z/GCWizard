/// Maler für „Tenctonese (Schreibschrift)“ (TL-53): Die verschieden breiten
/// Zeichen einer Zeile schließen lückenlos aneinander an.
library;

import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../../src/views/symbol_painter.dart';
import '../../../src/views/symbol_sheet.dart';

SymbolPainterBuilder createPainter() => const TenctoneseCursivePainter();

/// Höhe der Bilder geteilt durch die Breite des breitesten.
const _heightRatio = 150 / 84;

final class TenctoneseCursivePainter extends SymbolSheetPainter {
  const TenctoneseCursivePainter();

  @override
  bool get ownImages => true;

  @override
  double get columnWidth => 36;

  @override
  SymbolSheet arrange(
    List<ui.Image> images, {
    required int columns,
    required double width,
  }) {
    final height = width / columns * _heightRatio;
    final rows = (images.length / columns).ceil();
    return (
      size: Size(width, rows * height),
      paint: (canvas) {
        var x = 0.0;
        for (final (i, image) in images.indexed) {
          if (i % columns == 0) x = 0;
          final imageWidth = image.width / image.height * height;
          paintSymbol(
            canvas,
            image,
            Offset(x, i ~/ columns * height) & Size(imageWidth, height),
          );
          x += imageWidth;
        }
      },
    );
  }
}
