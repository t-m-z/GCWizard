/// Umsetzung der Karte mit `flutter_map` und OpenStreetMap. Einzige Datei, die
/// `flutter_map` und `latlong2` kennt (Wrapper-Pflicht, Q4).
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:latlong2/latlong.dart';

import 'map_surface.dart';

const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Kennung für den Kachelserver, wie OpenStreetMap sie verlangt.
const _userAgent = 'de.sman42.gc_wizard';

/// Größte Stufe, für die OpenStreetMap Kacheln hat.
const _maxZoom = 19.0;

/// Ausschnitt einer leeren Karte: Mitteleuropa.
const _emptyCenter = LatLng(50, 10);
const _emptyZoom = 5.0;

/// Ein einzelner Punkt füllt sonst die größte Stufe.
const _fitMaxZoom = 16.0;

final class FlutterMapSurface implements MapSurface {
  const FlutterMapSurface();

  @override
  Widget build({
    required List<MapMarker> markers,
    required List<MapPath> paths,
    required MapSurfaceController controller,
    ValueChanged<Coordinate>? onTap,
    ValueChanged<Coordinate>? onLongPress,
  }) => _FlutterMap(
    markers: markers,
    paths: paths,
    controller: controller,
    onTap: onTap,
    onLongPress: onLongPress,
  );
}

class _FlutterMap extends StatefulWidget {
  const _FlutterMap({
    required this.markers,
    required this.paths,
    required this.controller,
    required this.onTap,
    required this.onLongPress,
  });

  final List<MapMarker> markers;
  final List<MapPath> paths;
  final MapSurfaceController controller;
  final ValueChanged<Coordinate>? onTap;
  final ValueChanged<Coordinate>? onLongPress;

  @override
  State<_FlutterMap> createState() => _FlutterMapState();
}

class _FlutterMapState extends State<_FlutterMap> {
  final _map = MapController();

  /// Die Linie unter dem Finger.
  final LayerHitNotifier<VoidCallback> _hit = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    widget.controller
      ..zoomIn = (() => _zoom(1))
      ..zoomOut = (() => _zoom(-1))
      ..fit = _fitAll
      ..center = (() => _coordinate(_map.camera.center))
      ..moveTo = ((c) => _map.move(_latLng(c), _map.camera.zoom));
  }

  @override
  void dispose() {
    widget.controller
      ..zoomIn = null
      ..zoomOut = null
      ..fit = null
      ..center = null
      ..moveTo = null;
    _map.dispose();
    _hit.dispose();
    super.dispose();
  }

  void _zoom(double step) =>
      _map.move(_map.camera.center, _map.camera.zoom + step);

  bool get _empty => widget.markers.isEmpty && widget.paths.isEmpty;

  void _fitAll() =>
      _empty ? _map.move(_emptyCenter, _emptyZoom) : _map.fitCamera(_fit);

  CameraFit get _fit => CameraFit.coordinates(
    coordinates: _continuous([
      for (final path in widget.paths) ...path.points,
      for (final marker in widget.markers) marker.coordinate,
    ]),
    // Platz für Beschriftungen, Knöpfe und Quellenangabe am Rand.
    padding: const EdgeInsets.fromLTRB(80, 96, 80, 64),
    maxZoom: _fitMaxZoom,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _build(constraints.biggest),
  );

  /// Der Ausschnitt steht vor dem ersten Bild fest. Mit `initialCameraFit`
  /// lüde das Paket zuerst Kacheln für seinen Standardort (Kiew).
  Widget _build(Size size) {
    final start = MapCamera(
      crs: const Epsg3857(),
      center: _emptyCenter,
      zoom: _emptyZoom,
      rotation: 0,
      nonRotatedSize: size,
      minZoom: 0,
      maxZoom: _maxZoom,
    );
    final camera = _empty ? start : _fit.fit(start);
    void Function(TapPosition, LatLng)? at(ValueChanged<Coordinate>? action) =>
        action == null ? null : (_, point) => action(_coordinate(point));
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: camera.center,
        initialZoom: camera.zoom,
        minZoom: 0,
        maxZoom: _maxZoom,
        onTap: at(widget.onTap),
        onLongPress: at(widget.onLongPress),
        onSecondaryTap: at(widget.onLongPress),
        // Drehen nützt hier nichts und verstellt sich beim Zoomen leicht.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: _tileUrl,
          userAgentPackageName: _userAgent,
          maxNativeZoom: _maxZoom.toInt(),
        ),
        GestureDetector(
          onTap: () => _hit.value?.hitValues.first(),
          child: PolylineLayer<VoidCallback>(
            hitNotifier: _hit,
            minimumHitbox: 16,
            polylines: [
              for (final path in widget.paths)
                Polyline(
                  points: _continuous(path.points),
                  color: path.color,
                  strokeWidth: 3,
                  hitValue: path.onTap,
                ),
            ],
          ),
        ),
        MarkerLayer(
          markers: [
            for (final marker in widget.markers)
              Marker(
                key: marker.key,
                point: _latLng(marker.coordinate),
                width: marker.size.width,
                height: marker.size.height,
                alignment: marker.centered
                    ? Alignment.center
                    : Alignment.topCenter,
                child: marker.onMove == null
                    ? marker.child
                    : _Movable(marker: marker),
              ),
          ],
        ),
        const Scalebar(alignment: Alignment.bottomLeft),
      ],
    );
  }
}

/// Verschiebt einen Marker mit dem Finger, die Karte bleibt stehen.
class _Movable extends StatefulWidget {
  const _Movable({required this.marker});

  final MapMarker marker;

  @override
  State<_Movable> createState() => _MovableState();
}

class _MovableState extends State<_Movable> {
  /// Stelle auf dem Bildschirm; `null`, solange niemand zieht.
  Offset? _at;

  void _move(Offset delta, {bool done = false}) {
    final camera = MapCamera.of(context);
    final at =
        (_at ??
            camera.latLngToScreenOffset(_latLng(widget.marker.coordinate))) +
        delta;
    _at = done ? null : at;
    widget.marker.onMove!(
      _coordinate(camera.screenOffsetToLatLng(at)),
      done: done,
    );
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    gestures: {
      PanGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
            PanGestureRecognizer.new,
            (recognizer) => recognizer
              // Sonst greift die Karte zuerst zu: Sie wartet 18 Pixel ab, ein
              // Zug in beliebiger Richtung das Doppelte von `touchSlop`.
              ..gestureSettings = const DeviceGestureSettings(touchSlop: 8)
              ..dragStartBehavior = DragStartBehavior.down
              ..onUpdate = ((details) => _move(details.delta))
              ..onEnd = ((_) => _move(Offset.zero, done: true)),
          ),
    },
    child: widget.marker.child,
  );
}

Coordinate _coordinate(LatLng point) =>
    normalizeCoordinate(point.latitude, point.longitude);

LatLng _latLng(Coordinate c) => LatLng(c.latitude, c.longitude);

/// Hält aufeinanderfolgende Längen beieinander: Von 179° nach -179° sind es 2°
/// über die Datumsgrenze und nicht 358° um die Erde.
List<LatLng> _continuous(List<Coordinate> path) {
  final out = <LatLng>[];
  for (final c in path) {
    var longitude = c.longitude;
    if (out.isNotEmpty) {
      longitude += 360 * ((out.last.longitude - longitude) / 360).round();
    }
    out.add(LatLng(c.latitude, longitude));
  }
  return out;
}
