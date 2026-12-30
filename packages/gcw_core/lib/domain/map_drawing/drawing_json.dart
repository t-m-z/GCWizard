/// Karten als JSON: in der Form der alten App und als GeoJSON (RFC 7946).
library;

import 'dart:convert';

import 'gpx_kml.dart' show readCoordinate;
import 'map_drawing.dart';

/// Die Form der alten App. Sie steht auch im Feld des Tools, im Speicher und in
/// Links. Nummern statt der alten Kennungen genügen: Beim Einfügen vergibt auch
/// die alte App neue.
String writeDrawing(MapDrawing drawing) {
  final ids = Map<DrawnPoint, String>.identity();
  String color(int value) =>
      '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  return jsonEncode({
    'points': [
      for (final (i, point) in drawing.points.indexed)
        {
          'uid': ids[point] = '${i + 1}',
          if (point.name.isNotEmpty) 'name': point.name,
          'lat': point.coordinate.latitude,
          'lon': point.coordinate.longitude,
          'format': ?point.format,
          if (!point.visible) 'visible': false,
          'color': color(point.color),
          'radius': ?point.radius,
          if (point.radius != null && point.circleColor != null) ...{
            'sameColor': false,
            'circleColor': color(point.circleColor!),
          },
          if (point.movable) 'edit': true,
        },
    ],
    'polylines': [
      for (final (i, line) in drawing.lines.indexed)
        {
          'uid': '${drawing.points.length + i + 1}',
          'pointIDs': [for (final point in line.points) ids[point]],
          'color': color(line.color),
          'type': line.course == Course.geodetic ? 'geodetic' : 'rhumb',
        },
    ],
  });
}

int? _color(Object? value) {
  if (value is! String || !value.startsWith('#')) return null;
  final digits = value.length == 4
      ? value.substring(1).split('').map((c) => '$c$c').join()
      : value.substring(1);
  return digits.length == 6 ? int.tryParse(digits, radix: 16) : null;
}

List<Map<String, Object?>> _maps(Object? value) => [
  if (value is List<Object?>)
    for (final item in value)
      if (item is Map<String, Object?>) item,
];

/// Liest auch die langen Namen, unter denen die alte App speichert. `null`,
/// wenn [data] keine Karte ist.
MapDrawing? readDrawing(Object? data) {
  if (data is! Map<String, Object?>) return null;
  if (data['points'] is! List && data['polylines'] is! List) return null;
  final byId = <String, DrawnPoint>{};
  final drawing = MapDrawing();
  for (final item in _maps(data['points'])) {
    final coordinate = readCoordinate(
      item['lat'] ?? item['latitude'],
      item['lon'] ?? item['longitude'],
    );
    if (coordinate == null) continue;
    final radius = switch (item['radius']) {
      final num r when r > 0 && r.isFinite => r.toDouble(),
      _ => null,
    };
    final sameColor = (item['sameColor'] ?? item['circleColorSameAsColor']);
    final format = item['format'] ?? item['coordinateFormat'];
    final point = DrawnPoint(
      coordinate,
      name: '${item['name'] ?? ''}',
      format: format is String ? format : null,
      color: _color(item['color']) ?? drawnPointColor,
      visible: (item['visible'] ?? item['isVisible']) != false,
      movable: (item['edit'] ?? item['isEditable']) == true,
      radius: radius,
      circleColor: radius != null && sameColor == false
          ? _color(item['circleColor']) ?? drawnPointColor
          : null,
    );
    drawing.points.add(point);
    byId['${item['uid'] ?? item['uuid']}'] = point;
  }
  for (final item in _maps(data['polylines'])) {
    final ids = item['pointIDs'] ?? item['pointUUIDs'];
    drawing.lines.add(
      DrawnLine(
        [
          if (ids is List<Object?>)
            for (final id in ids) ?byId['$id'],
        ],
        color: _color(item['color']) ?? drawnLineColor,
        course: item['type'] == 'rhumb' ? Course.rhumbline : Course.geodetic,
      ),
    );
  }
  return drawing..cleanLines();
}

/// Liest jedes GeoJSON-Objekt. `null`, wenn [data] keines ist.
MapDrawing? readGeoJson(Object? data) {
  final drawing = MapDrawing();
  if (!_readGeoJson(drawing, data, '')) return null;
  return drawing
    ..restoreCircles()
    ..mergeEqual();
}

bool _readGeoJson(MapDrawing drawing, Object? data, String label) {
  if (data is! Map<String, Object?>) return false;
  final properties = data['properties'];
  for (final source in [
    data,
    if (properties is Map<String, Object?>) properties,
  ]) {
    if (label.isNotEmpty) break;
    label = '${source['name'] ?? source['title'] ?? ''}';
  }

  DrawnPoint? point(Object? position) {
    // Hinter Länge und Breite darf die Höhe stehen.
    if (position is! List<Object?> || position.length < 2) return null;
    final coordinate = readCoordinate(position[1], position[0]);
    return coordinate == null ? null : DrawnPoint(coordinate, name: label);
  }

  List<Object?> list(Object? value) =>
      value is List<Object?> ? value : const [];

  void line(Object? positions) {
    final points = [for (final position in list(positions)) ?point(position)];
    drawing.points.addAll(points);
    if (points.length > 1) drawing.lines.add(DrawnLine(points));
  }

  final coordinates = data['coordinates'];
  switch (data['type']) {
    case 'FeatureCollection':
      for (final feature in list(data['features'])) {
        _readGeoJson(drawing, feature, '');
      }
    case 'Feature':
      _readGeoJson(drawing, data['geometry'], label);
    case 'GeometryCollection':
      for (final geometry in list(data['geometries'])) {
        _readGeoJson(drawing, geometry, label);
      }
    case 'Point':
      if (point(coordinates) case final point?) drawing.points.add(point);
    case 'MultiPoint':
      for (final position in list(coordinates)) {
        if (point(position) case final point?) drawing.points.add(point);
      }
    case 'LineString':
      line(coordinates);
    case 'MultiLineString' || 'Polygon':
      list(coordinates).forEach(line);
    case 'MultiPolygon':
      for (final polygon in list(coordinates)) {
        list(polygon).forEach(line);
      }
    default:
      return false;
  }
  return true;
}

/// Kreise und Farben kennt GeoJSON nicht; ein Kreis steht als Fläche darin.
String writeGeoJson(MapDrawing drawing) {
  List<double> position(DrawnPoint point) => [
    point.coordinate.longitude,
    point.coordinate.latitude,
  ];
  Map<String, Object?> feature(
    String type,
    Object coordinates, [
    String name = '',
  ]) => {
    'type': 'Feature',
    'geometry': {'type': type, 'coordinates': coordinates},
    'properties': {if (name.isNotEmpty) 'name': name},
  };
  return jsonEncode({
    'type': 'FeatureCollection',
    'features': [
      for (final point in drawing.points)
        feature('Point', position(point), point.name),
      for (final point in drawing.points)
        if (point.radius case final radius?)
          feature('Polygon', [
            [
              // Der äußere Rand läuft gegen den Uhrzeigersinn.
              for (final c in circlePath(point.coordinate, radius).reversed)
                [c.longitude, c.latitude],
            ],
          ]),
      for (final line in drawing.lines)
        if (line.points.length > 3 &&
            identical(line.points.first, line.points.last))
          feature('Polygon', [
            [for (final point in line.points) position(point)],
          ])
        else
          feature('LineString', [
            for (final point in line.points) position(point),
          ]),
    ],
  });
}
