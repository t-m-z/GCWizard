/// Maler des Tools `flag_lookup` (ADR-0051, BODY-014): zeichnet die Folge der
/// Länder als Streifen aus Kacheln. Der Maler ist ein **Beleg des Weges**
/// (Kern liefert Daten, UI malt); echte Flaggenbilder kämen über
/// `SymbolEntry.image`. Hier malt er je Land eine Kachel mit einer aus dem Code
/// abgeleiteten Farbe und den zwei Buchstaben, ohne Bilddateien.
///
/// Liegt im App-Ordner des Tools (`gcw_app/lib/tools/<kategorie>/<id>/painter.dart`);
/// der Generator trägt ihn in `custom_views.g.dart` ein (deferred).
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../src/views/symbol_painter.dart';

/// Einstieg für den Generator (BODY-014): liefert den Maler des Tools.
SymbolPainterBuilder createPainter() => const FlagStripPainterBuilder();

final class FlagStripPainterBuilder extends SymbolPainterBuilder {
  const FlagStripPainterBuilder();

  @override
  Widget? build(BuildContext context, SymbolPaintRequest request) {
    if (request.symbols.isEmpty) return null;
    final codes = [for (final s in request.symbols) s.code];
    return Semantics(
      label: codes.join(' '), // Textalternative zum Bild
      excludeSemantics: true,
      child: SizedBox(
        key: const ValueKey('symbols.painter'),
        height: FlagStripPainter.tileHeight,
        width: double.infinity,
        child: CustomPaint(
          painter: FlagStripPainter(
            codes,
            textColor: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Zeichnet je Code eine Kachel; zu viele Kacheln brechen nicht um, sondern
/// werden schmaler (Mindestbreite 24 dp), der Rest wird abgeschnitten.
final class FlagStripPainter extends CustomPainter {
  FlagStripPainter(this.codes, {required this.textColor});

  static const double tileHeight = 48;
  final List<String> codes;
  final Color textColor;

  /// Farbton 0–359 aus dem Code: gleiche Länder, gleiche Farbe.
  static double hueOf(String code) =>
      code.codeUnits.fold<int>(7, (h, u) => (h * 31 + u) % 360).toDouble();

  @override
  void paint(Canvas canvas, Size size) {
    if (codes.isEmpty) return;
    final width = math.max(24.0, math.min(64.0, size.width / codes.length));
    for (var i = 0; i < codes.length; i++) {
      final rect = Rect.fromLTWH(i * width, 0, width - 2, size.height);
      if (rect.left >= size.width) break;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()
          ..color = HSLColor.fromAHSL(1, hueOf(codes[i]), 0.5, 0.8).toColor(),
      );
      final text = TextPainter(
        text: TextSpan(
          text: codes[i],
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rect.width);
      text.paint(
        canvas,
        Offset(
          rect.left + (rect.width - text.width) / 2,
          (size.height - text.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(FlagStripPainter old) =>
      old.textColor != textColor || old.codes.join(',') != codes.join(',');
}
