/// Gemeinsamer Teil der Maler, die Symbolbilder auf eigene Weise anordnen
/// (TL-53, ADR-0051): Bilder dekodieren, Spalten an die Breite anpassen, malen.
/// Ein Maler liefert nur seine Geometrie ([SymbolSheetPainter.arrange]).
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'symbol_painter.dart';

/// Ein fertig berechnetes Blatt: seine Größe und wie es gemalt wird.
typedef SymbolSheet = ({Size size, void Function(Canvas canvas) paint});

abstract class SymbolSheetPainter extends SymbolPainterBuilder {
  const SymbolSheetPainter();

  /// Gewünschte Breite einer Spalte. Schmaler wird sie nur, wenn schon eine
  /// einzige Spalte nicht passt.
  double get columnWidth;

  /// So viele Symbole stehen zusammen in einer Kachel.
  int get symbolsPerTile => 1;

  /// Ordnet [images] in [columns] Spalten auf der Breite [width] an.
  SymbolSheet arrange(
    List<ui.Image> images, {
    required int columns,
    required double width,
  });

  @override
  Widget? build(BuildContext context, SymbolPaintRequest request) {
    if (request.symbols.isEmpty) return null;
    return Semantics(
      container: true,
      label: [for (final s in request.symbols) s.code].join(' '),
      image: true,
      excludeSemantics: true,
      child: _SheetView(painter: this, request: request),
    );
  }
}

/// Malt [image] in [rect], um dessen Mitte um [degrees] Grad gedreht.
void paintTurned(Canvas canvas, ui.Image image, Rect rect, double degrees) {
  canvas
    ..save()
    ..translate(rect.center.dx, rect.center.dy)
    ..rotate(degrees * math.pi / 180);
  paintSymbol(
    canvas,
    image,
    Rect.fromCenter(
      center: Offset.zero,
      width: rect.width,
      height: rect.height,
    ),
  );
  canvas.restore();
}

/// Malt [image] unverzerrt in die Mitte von [rect].
void paintSymbol(Canvas canvas, ui.Image image, Rect rect) =>
    paintImage(canvas: canvas, rect: rect, image: image, fit: BoxFit.contain);

class _SheetView extends StatefulWidget {
  const _SheetView({required this.painter, required this.request});

  final SymbolSheetPainter painter;
  final SymbolPaintRequest request;

  @override
  State<_SheetView> createState() => _SheetViewState();
}

class _SheetViewState extends State<_SheetView> {
  /// Dekodierte Bilder der ganzen Tabelle: höchstens einige Dutzend kleine.
  Map<String, ui.Image> _images = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_decode());
  }

  @override
  void didUpdateWidget(_SheetView old) {
    super.didUpdateWidget(old);
    if (!identical(old.request.images, widget.request.images)) {
      unawaited(_decode());
    }
  }

  @override
  void dispose() {
    _disposeAll(_images);
    super.dispose();
  }

  Future<void> _decode() async {
    final source = widget.request.images;
    final decoded = <String, ui.Image>{};
    for (final MapEntry(:key, :value) in source.entries) {
      try {
        decoded[key] = await _decodeOne(value);
      } on Object catch (error, stack) {
        // Ein kaputtes Bild fehlt im Blatt; der Fehler wird gemeldet (Q1).
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'gcw_app views',
            context: ErrorDescription('beim Dekodieren von $key'),
          ),
        );
      }
    }
    if (!mounted || !identical(source, widget.request.images)) {
      _disposeAll(decoded);
      return;
    }
    final old = _images;
    setState(() => _images = decoded);
    _disposeAll(old);
  }

  static Future<ui.Image> _decodeOne(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  static void _disposeAll(Map<String, ui.Image> images) {
    for (final image in images.values) {
      image.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = [
      for (final SymbolEntry s in widget.request.symbols) ?_images[s.image],
    ];
    if (images.isEmpty) return const SizedBox.shrink();
    final painter = widget.painter;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tiles = (images.length / painter.symbolsPerTile).ceil();
        final fitting = constraints.maxWidth ~/ painter.columnWidth;
        final columns = fitting.clamp(1, tiles);
        final sheet = painter.arrange(
          images,
          columns: columns,
          width: math.min(constraints.maxWidth, columns * painter.columnWidth),
        );
        return CustomPaint(
          key: const ValueKey('symbols.painter'),
          size: sheet.size,
          painter: _SheetCanvas(sheet, images),
        );
      },
    );
  }
}

class _SheetCanvas extends CustomPainter {
  _SheetCanvas(this.sheet, this.images);

  final SymbolSheet sheet;
  final List<ui.Image> images;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & sheet.size;
    canvas
      ..clipRect(area)
      // Immer weiß, wie bei den einzelnen Symbolen.
      ..drawRect(area, Paint()..color = Colors.white);
    sheet.paint(canvas);
  }

  @override
  bool shouldRepaint(_SheetCanvas old) =>
      old.sheet.size != sheet.size || !listEquals(old.images, images);
}
