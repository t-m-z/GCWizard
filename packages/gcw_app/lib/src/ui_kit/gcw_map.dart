/// `GcwMap`: zeigt eine `MapScene` (ADR-0013, COMP-006). Beschriftungen, Knöpfe
/// und Quellenangabe entstehen hier, Kacheln und Linien zeichnet der
/// [MapSurface].
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../platform/map/map_surface.dart';
import '../l10n.dart';
import '../services.dart' show UrlOpener;
import '../tokens.dart';

final _copyright = Uri.parse('https://www.openstreetmap.org/copyright');

/// Öffnet die Karte über die ganze Seite. Erst dann lädt sie Kacheln: Vorher
/// erfährt kein fremder Server etwas über die Koordinaten.
Future<void> showMapDialog(
  BuildContext context, {
  required MapScene scene,
  required String locale,
  required MapSurface surface,
  required UrlOpener openUrl,
  String? format,
}) => showDialog<void>(
  context: context,
  builder: (dialog) => Dialog.fullscreen(
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('map.close'),
          tooltip: tr(locale, 'map.close'),
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(dialog).pop(),
        ),
        title: Text(tr(locale, 'result.map')),
      ),
      body: GcwMap(
        scene: scene,
        locale: locale,
        surface: surface,
        openUrl: openUrl,
        format: coordinateFormatByKey(format ?? '') ?? catalogs.defaultFormat!,
      ),
    ),
  ),
);

class GcwMap extends StatefulWidget {
  const GcwMap({
    super.key,
    required this.scene,
    required this.locale,
    required this.surface,
    required this.openUrl,
    required this.format,
  });

  final MapScene scene;
  final String locale;
  final MapSurface surface;
  final UrlOpener openUrl;

  /// Format der Koordinaten an den Markern.
  final CoordinateFormatInfo format;

  @override
  State<GcwMap> createState() => _GcwMapState();
}

class _GcwMapState extends State<GcwMap> {
  final _controller = MapSurfaceController();

  static const _markerSize = Size(180, 72);

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: widget.surface.build(
          markers: [for (final point in widget.scene.points) _marker(point)],
          lines: [for (final line in widget.scene.lines) line.path],
          lineColor: GcwMapColors.line,
          controller: _controller,
        ),
      ),
      PositionedDirectional(
        end: GcwMetrics.space12,
        top: GcwMetrics.space12,
        child: Column(
          children: [
            _button('map.zoom_in', Icons.add, () => _controller.zoomIn),
            _button('map.zoom_out', Icons.remove, () => _controller.zoomOut),
            _button('map.fit', Icons.fit_screen, () => _controller.fit),
          ],
        ),
      ),
      PositionedDirectional(
        end: 0,
        bottom: 0,
        // OpenStreetMap verlangt die Quelle mit Link auf jeder Karte.
        child: SafeArea(
          child: ColoredBox(
            color: GcwMapColors.outline,
            child: TextButton(
              key: const ValueKey('map.attribution'),
              onPressed: () => widget.openUrl(_copyright),
              child: Text(
                tr(widget.locale, 'map.attribution'),
                style: const TextStyle(
                  color: GcwMapColors.text,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  /// Der Knopf fragt die Aktion erst beim Tippen ab: Die Karte trägt sie beim
  /// eigenen Aufbau ein.
  Widget _button(String key, IconData icon, VoidCallback? Function() action) =>
      Padding(
        padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
        child: IconButton.filledTonal(
          key: ValueKey(key),
          tooltip: tr(widget.locale, key),
          icon: Icon(icon),
          onPressed: () => action()?.call(),
        ),
      );

  MapMarker _marker(MapPoint point) {
    final name = tr(widget.locale, point.labelKey);
    final label = point.number == null ? name : '$name ${point.number}';
    final coordinate = widget.format.format(
      point.coordinate,
      widget.format.options(),
    );
    final color = switch (point.role) {
      MapPointRole.input => GcwMapColors.input,
      MapPointRole.result => GcwMapColors.result,
    };
    return MapMarker(
      coordinate: point.coordinate,
      size: _markerSize,
      // Antippen zeigt die Koordinate.
      child: Tooltip(
        message: '$label\n$coordinate',
        triggerMode: TooltipTriggerMode.tap,
        showDuration: const Duration(seconds: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: GcwMapColors.outline,
                  border: Border.all(color: color),
                  borderRadius: BorderRadius.circular(GcwMetrics.space4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GcwMetrics.space4,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: GcwMapColors.text),
                  ),
                ),
              ),
            ),
            // Das Symbol hat unten Luft; die Spitze soll den Ort treffen.
            Transform.translate(
              offset: const Offset(0, 3),
              child: Icon(Icons.location_on, color: color, size: 36),
            ),
          ],
        ),
      ),
    );
  }
}
