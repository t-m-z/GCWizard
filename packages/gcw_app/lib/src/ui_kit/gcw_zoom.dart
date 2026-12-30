/// Bilder und Zeichnungen vergrößern (UI-199, UI-394–397).
///
/// [GcwZoomable] macht ein Bild antippbar, [GcwZoomPanel] ist die zoombare
/// Fläche im Vollbild.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';

/// Öffnet beim Antippen [full] im Vollbild.
class GcwZoomable extends StatelessWidget {
  const GcwZoomable({
    super.key,
    required this.locale,
    required this.title,
    required this.full,
    required this.child,
  });

  final String locale;
  final String title;

  /// Baut den Inhalt des Vollbilds. Er füllt die Fläche selbst aus.
  final WidgetBuilder full;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tr(locale, 'zoom.open'),
    excludeFromSemantics: true,
    child: Semantics(
      container: true,
      button: true,
      label: tr(locale, 'zoom.open'),
      child: InkWell(
        key: const ValueKey('zoom.open'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (dialog) => Dialog.fullscreen(
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  key: const ValueKey('zoom.close'),
                  tooltip: tr(locale, 'close'),
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(dialog).pop(),
                ),
                title: Text(title),
              ),
              body: SafeArea(
                child: GcwZoomPanel(locale: locale, child: full(dialog)),
              ),
            ),
          ),
        ),
        child: child,
      ),
    ),
  );
}

/// Zwei Finger, Mausrad, Ziehen und Knöpfe.
class GcwZoomPanel extends StatefulWidget {
  const GcwZoomPanel({
    super.key,
    required this.locale,
    required this.child,
    this.maxScale = 16,
  });

  final String locale;
  final Widget child;
  final double maxScale;

  @override
  State<GcwZoomPanel> createState() => _GcwZoomPanelState();
}

class _GcwZoomPanelState extends State<GcwZoomPanel> {
  final _transform = TransformationController();
  Size _size = Size.zero;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  /// Vergrößert um [factor]; die Mitte bleibt stehen, soweit der Rand es
  /// zulässt.
  void _zoom(double factor) {
    final old = _transform.value.getMaxScaleOnAxis();
    final scale = (old * factor).clamp(1.0, widget.maxScale);
    final position = _transform.value.getTranslation();
    double shift(double offset, double length) =>
        (length / 2 - (length / 2 - offset) * scale / old).clamp(
          length * (1 - scale),
          0.0,
        );
    _transform.value = Matrix4.identity()
      ..setTranslationRaw(
        shift(position.x, _size.width),
        shift(position.y, _size.height),
        0,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _size = constraints.biggest;
            return InteractiveViewer(
              transformationController: _transform,
              minScale: 1,
              maxScale: widget.maxScale,
              child: SizedBox.fromSize(size: _size, child: widget.child),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(GcwMetrics.space8),
        child: ListenableBuilder(
          listenable: _transform,
          builder: (context, _) {
            final scale = _transform.value.getMaxScaleOnAxis();
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (name, icon, factor, enabled) in [
                  ('out', Icons.zoom_out, 0.5, scale > 1.001),
                  ('reset', Icons.fit_screen, 0.0, scale > 1.001),
                  ('in', Icons.zoom_in, 2.0, scale < widget.maxScale - 0.001),
                ])
                  IconButton(
                    key: ValueKey('zoom.$name'),
                    tooltip: switch (name) {
                      'out' => tr(widget.locale, 'map.zoom_out'),
                      'in' => tr(widget.locale, 'map.zoom_in'),
                      _ => tr(widget.locale, 'zoom.reset'),
                    },
                    icon: Icon(icon),
                    onPressed: enabled ? () => _zoom(factor) : null,
                  ),
              ],
            );
          },
        ),
      ),
    ],
  );
}
