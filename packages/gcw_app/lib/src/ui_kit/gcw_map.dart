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
/// erfährt kein fremder Server etwas über die Koordinaten. Mit [onKeep] gibt es
/// einen Knopf, der die Karte schließt und sie zum Bearbeiten übernimmt.
Future<void> showMapDialog(
  BuildContext context, {
  required MapScene scene,
  required String locale,
  required MapSurface surface,
  required UrlOpener openUrl,
  String? format,
  Ellipsoid ellipsoid = Ellipsoid.wgs84,
  VoidCallback? onKeep,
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
        actions: [
          if (onKeep != null)
            TextButton.icon(
              key: const ValueKey('map.keep'),
              onPressed: () {
                Navigator.of(dialog).pop();
                onKeep();
              },
              icon: const Icon(Icons.edit_location_alt_outlined),
              label: Text(tr(locale, 'map.keep')),
            ),
        ],
      ),
      body: GcwMap(
        scene: scene,
        locale: locale,
        surface: surface,
        openUrl: openUrl,
        format: coordinateFormatByKey(format ?? '') ?? catalogs.defaultFormat!,
        ellipsoid: ellipsoid,
      ),
    ),
  ),
);

/// Beschriftung von [point] in der Sprache [locale].
String mapPointName(String locale, MapPoint point) {
  final name = tr(locale, point.labelKey);
  return point.number == null ? name : '$name ${point.number}';
}

Color mapPointColor(MapPoint point) => switch (point.role) {
  MapPointRole.input => GcwMapColors.input,
  MapPointRole.result => GcwMapColors.result,
};

class GcwMap extends StatefulWidget {
  const GcwMap({
    super.key,
    required this.scene,
    required this.locale,
    required this.surface,
    required this.openUrl,
    required this.format,
    this.ellipsoid = Ellipsoid.wgs84,
  });

  final MapScene scene;
  final String locale;
  final MapSurface surface;
  final UrlOpener openUrl;

  /// Format der Koordinaten an den Markern.
  final CoordinateFormatInfo format;
  final Ellipsoid ellipsoid;

  @override
  State<GcwMap> createState() => _GcwMapState();
}

class _GcwMapState extends State<GcwMap> {
  final _controller = MapSurfaceController();

  static const _markerSize = Size(180, 72);

  @override
  Widget build(BuildContext context) => GcwMapFrame(
    controller: _controller,
    locale: widget.locale,
    openUrl: widget.openUrl,
    child: widget.surface.build(
      markers: [for (final point in widget.scene.points) _marker(point)],
      paths: [
        for (final line in widget.scene.lines)
          MapPath(line.path, color: GcwMapColors.line),
      ],
      controller: _controller,
    ),
  );

  MapMarker _marker(MapPoint point) {
    final label = mapPointName(widget.locale, point);
    final coordinate = widget.format.format(
      point.coordinate,
      widget.format.options(null, widget.ellipsoid),
    );
    final color = mapPointColor(point);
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
            Flexible(child: GcwMapLabel(label, color: color)),
            GcwMapPin(color: color),
          ],
        ),
      ),
    );
  }
}

/// Knöpfe und Quellenangabe um eine Karte.
class GcwMapFrame extends StatelessWidget {
  const GcwMapFrame({
    super.key,
    required this.controller,
    required this.locale,
    required this.openUrl,
    required this.child,
    this.buttons = const [],
  });

  final MapSurfaceController controller;
  final String locale;
  final UrlOpener openUrl;

  /// Die gezeichnete Karte des [MapSurface].
  final Widget child;

  /// Weitere Knöpfe unter denen zum Zoomen.
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: child),
      PositionedDirectional(
        end: GcwMetrics.space12,
        top: GcwMetrics.space12,
        child: Column(
          spacing: GcwMetrics.space8,
          children: [
            _button('map.zoom_in', Icons.add, () => controller.zoomIn),
            _button('map.zoom_out', Icons.remove, () => controller.zoomOut),
            _button('map.fit', Icons.fit_screen, () => controller.fit),
            ...buttons,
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
              onPressed: () => openUrl(_copyright),
              child: Text(
                tr(locale, 'map.attribution'),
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
      IconButton.filledTonal(
        key: ValueKey(key),
        tooltip: tr(locale, key),
        icon: Icon(icon),
        onPressed: () => action()?.call(),
      );
}

/// Beschriftung über einer Nadel.
class GcwMapLabel extends StatelessWidget {
  const GcwMapLabel(this.text, {super.key, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: GcwMapColors.outline,
      border: Border.all(color: color),
      borderRadius: BorderRadius.circular(GcwMetrics.space4),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: GcwMetrics.space4),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: GcwMapColors.text),
      ),
    ),
  );
}

class GcwMapPin extends StatelessWidget {
  const GcwMapPin({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Transform.translate(
    // Das Symbol hat unten Luft; die Spitze soll den Ort treffen.
    offset: const Offset(0, 3),
    child: Icon(
      Icons.location_on,
      color: color,
      size: 36,
      // Helle Nadeln heben sich sonst nicht von der Karte ab.
      shadows: const [
        Shadow(color: GcwMapColors.text, blurRadius: 3),
        Shadow(color: GcwMapColors.outline, blurRadius: 1),
      ],
    ),
  );
}
