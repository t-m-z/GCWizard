/// `GcwQrCode`: zeichnet einen QR-Code, immer dunkel auf weißer Fläche
/// (ui:APP-126, THM-19). Im dunklen Theme umgekehrt könnten ihn viele Kameras
/// nicht lesen.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

// GCW-DATA-COLOR
const _light = Color(0xFFFFFFFF);
// GCW-DATA-COLOR
const _dark = Color(0xFF000000);

class GcwQrCode extends StatefulWidget {
  const GcwQrCode({super.key, required this.text, required this.semanticLabel});

  /// Inhalt; muss in einen QR-Code passen (`fitsQr`).
  final String text;

  /// Beschreibung für Screenreader; ein Bild ist für sie sonst leer.
  final String semanticLabel;

  @override
  State<GcwQrCode> createState() => _GcwQrCodeState();
}

class _GcwQrCodeState extends State<GcwQrCode> {
  late List<List<bool>> _modules = qrModules(widget.text);

  @override
  void didUpdateWidget(GcwQrCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _modules = qrModules(widget.text);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: widget.semanticLabel,
    child: AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _QrPainter(_modules, MediaQuery.devicePixelRatioOf(context)),
      ),
    ),
  );
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.modules, this.pixelRatio);

  final List<List<bool>> modules;
  final double pixelRatio;

  /// Heller Rand in Feldern, wie ihn Lesegeräte erwarten.
  static const _quietZone = 4;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16)),
      Paint()..color = _light,
    );
    // Ganze Gerätepixel je Feld, damit alle Felder gleich groß sind.
    final fit = size.shortestSide / (modules.length + 2 * _quietZone);
    final pixels = (fit * pixelRatio).floor();
    final module = pixels < 1 ? fit : pixels / pixelRatio;
    final start = (size.shortestSide - module * modules.length) / 2;
    final paint = Paint()
      ..color = _dark
      ..isAntiAlias = false;
    for (final (y, row) in modules.indexed) {
      // Nebeneinander liegende dunkle Felder als ein Balken: keine Fugen.
      for (var x = 0; x < row.length; x++) {
        if (!row[x]) continue;
        final from = x;
        while (x < row.length && row[x]) {
          x++;
        }
        canvas.drawRect(
          Rect.fromLTWH(
            start + from * module,
            start + y * module,
            (x - from) * module,
            module,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) =>
      old.modules != modules || old.pixelRatio != pixelRatio;
}
