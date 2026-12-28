/// Umsetzung der Karte mit `flutter_map` und OpenStreetMap. Einzige Datei, die
/// `flutter_map` und `latlong2` kennt (Wrapper-Pflicht, Q4).
library;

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

/// Ein einzelner Punkt füllt sonst die größte Stufe.
const _fitMaxZoom = 16.0;

final class FlutterMapSurface implements MapSurface {
  const FlutterMapSurface();

  @override
  Widget build({
    required List<MapMarker> markers,
    required List<List<Coordinate>> lines,
    required Color lineColor,
    required MapSurfaceController controller,
  }) => _FlutterMap(
    markers: markers,
    lines: lines,
    lineColor: lineColor,
    controller: controller,
  );
}

class _FlutterMap extends StatefulWidget {
  const _FlutterMap({
    required this.markers,
    required this.lines,
    required this.lineColor,
    required this.controller,
  });

  final List<MapMarker> markers;
  final List<List<Coordinate>> lines;
  final Color lineColor;
  final MapSurfaceController controller;

  @override
  State<_FlutterMap> createState() => _FlutterMapState();
}

class _FlutterMapState extends State<_FlutterMap> {
  final _map = MapController();

  @override
  void initState() {
    super.initState();
    widget.controller
      ..zoomIn = (() => _zoom(1))
      ..zoomOut = (() => _zoom(-1))
      ..fit = (() => _map.fitCamera(_fit));
  }

  @override
  void dispose() {
    widget.controller
      ..zoomIn = null
      ..zoomOut = null
      ..fit = null;
    _map.dispose();
    super.dispose();
  }

  void _zoom(double step) =>
      _map.move(_map.camera.center, _map.camera.zoom + step);

  CameraFit get _fit => CameraFit.coordinates(
    coordinates: _continuous([
      for (final line in widget.lines) ...line,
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
    final camera = _fit.fit(
      MapCamera(
        crs: const Epsg3857(),
        center: const LatLng(0, 0),
        zoom: 0,
        rotation: 0,
        nonRotatedSize: size,
        minZoom: 0,
        maxZoom: _maxZoom,
      ),
    );
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: camera.center,
        initialZoom: camera.zoom,
        minZoom: 0,
        maxZoom: _maxZoom,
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
        PolylineLayer(
          polylines: [
            for (final line in widget.lines)
              Polyline(
                points: _continuous(line),
                color: widget.lineColor,
                strokeWidth: 3,
              ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (final marker in widget.markers)
              Marker(
                point: _latLng(marker.coordinate),
                width: marker.size.width,
                height: marker.size.height,
                alignment: Alignment.topCenter,
                child: marker.child,
              ),
          ],
        ),
        const Scalebar(alignment: Alignment.bottomLeft),
      ],
    );
  }
}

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
