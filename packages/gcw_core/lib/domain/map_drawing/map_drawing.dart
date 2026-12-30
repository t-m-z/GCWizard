/// Eine selbst gezeichnete Karte: Punkte mit Umkreis und Linien zwischen ihnen
/// (COMP-006, COMP-008). Reine Daten; gezeichnet wird in der App.
///
/// Dateien rechnen mit WGS84, die Anzeige mit dem Ellipsoid der Einstellungen.
library;

import 'dart:math';

import '../coordinates/course.dart';
import '../coordinates/geodesy.dart';

export '../coordinates/course.dart' show Course;
export '../coordinates/distance_bearing.dart' show DistanceBearing;

const drawnPointColor = 0x000000;
const drawnLineColor = 0xF44336;

/// Farben sind `0xRRGGBB`.
final class DrawnPoint {
  DrawnPoint(
    this.coordinate, {
    this.name = '',
    this.format,
    this.color = drawnPointColor,
    this.visible = true,
    this.movable = true,
    this.radius,
    this.circleColor,
  });

  Coordinate coordinate;
  String name;

  /// Schlüssel des Koordinatenformats; `null` = Standardformat.
  String? format;
  int color;

  /// Unsichtbare Punkte halten nur Linien und Kreise.
  bool visible;

  /// Lässt sich auf der Karte verschieben.
  bool movable;

  /// Halbmesser des Umkreises in Metern; `null` = kein Kreis.
  double? radius;

  /// `null` = wie der Punkt.
  int? circleColor;

  int get shownCircleColor => circleColor ?? color;
}

final class DrawnLine {
  DrawnLine(
    this.points, {
    this.color = drawnLineColor,
    this.course = Course.geodetic,
  });

  final List<DrawnPoint> points;
  int color;
  Course course;

  /// Länge und Richtungen der Abschnitte.
  List<DistanceBearing> sections([Ellipsoid ellipsoid = Ellipsoid.wgs84]) => [
    for (var i = 1; i < points.length; i++)
      course.distanceBearingOf(
        points[i - 1].coordinate,
        points[i].coordinate,
        ellipsoid,
      ),
  ];

  double length([Ellipsoid ellipsoid = Ellipsoid.wgs84]) =>
      sections(ellipsoid).fold(0, (sum, section) => sum + section.distance);

  /// Die Linie für die Karte, mit den nötigen Zwischenpunkten.
  List<Coordinate> path([Ellipsoid ellipsoid = Ellipsoid.wgs84]) => [
    if (points.isNotEmpty) points.first.coordinate,
    for (var i = 1; i < points.length; i++)
      ...course
          .line(points[i - 1].coordinate, points[i].coordinate, ellipsoid)
          .path
          .skip(1),
  ];

  /// Derselbe Punkt zweimal hintereinander ist kein Abschnitt.
  void _clean() {
    for (var i = points.length - 1; i > 0; i--) {
      if (identical(points[i], points[i - 1])) points.removeAt(i);
    }
  }
}

/// Jeder Punkt einer Linie steht auch in [points].
final class MapDrawing {
  MapDrawing([List<DrawnPoint>? points, List<DrawnLine>? lines])
    : points = points ?? [],
      lines = lines ?? [];

  final List<DrawnPoint> points;
  final List<DrawnLine> lines;

  bool get isEmpty => points.isEmpty && lines.isEmpty;

  void addAll(MapDrawing other) {
    points.addAll(other.points);
    lines.addAll(other.lines);
  }

  /// Entfernt den Punkt auch aus den Linien. Eine Linie mit weniger als zwei
  /// Punkten entfällt.
  void removePoint(DrawnPoint point) {
    points.remove(point);
    for (final line in lines) {
      line.points.removeWhere((other) => identical(other, point));
    }
    cleanLines();
  }

  /// Mit [withPoints] verschwinden auch ihre Punkte, außer wenn eine andere
  /// Linie sie braucht.
  void removeLine(DrawnLine line, {bool withPoints = false}) {
    lines.remove(line);
    if (!withPoints) return;
    final used = {for (final other in lines) ...other.points};
    final own = line.points.toSet();
    points.removeWhere((point) => own.contains(point) && !used.contains(point));
  }

  void cleanLines() {
    for (final line in lines) {
      line._clean();
    }
    lines.removeWhere((line) => line.points.length < 2);
  }

  /// Vereint Punkte, die weniger als [distance] Meter auseinanderliegen: Auf
  /// der Karte sieht man sie als einen. Der erste behält seine Angaben und
  /// rückt in die Mitte; was ihm fehlt, übernimmt er. Liefert, wie viele
  /// Punkte weggefallen sind.
  int mergeClose({double distance = 1.8}) => _merge((a, b) {
    // Ein Breitengrad hat mindestens 110 km; das spart fast alle Rechnungen.
    if ((a.latitude - b.latitude).abs() * 110000 > distance) return false;
    return distanceBearing(a, b, Ellipsoid.wgs84).distance < distance;
  });

  /// Wie [mergeClose], aber nur bei genau gleichem Ort: In Dateien steht jeder
  /// Punkt einer Linie noch einmal.
  void mergeEqual() {
    final groups = <Coordinate, List<DrawnPoint>>{};
    for (final point in points) {
      groups.putIfAbsent(point.coordinate, () => []).add(point);
    }
    _join(groups.values);
  }

  /// Macht aus Linien, die ein Kreis um einen Punkt sind, dessen Umkreis:
  /// Dateiformate kennen keine Kreise.
  void restoreCircles([Ellipsoid ellipsoid = Ellipsoid.wgs84]) {
    final onLines = {for (final line in lines) ...line.points};
    final centers = [
      for (final point in points)
        if (!onLines.contains(point)) point,
    ];
    for (final line in [...lines]) {
      final path = [for (final point in line.points) point.coordinate];
      if (!equalsCoordinate(path.first, path.last)) continue;
      for (final center in centers) {
        if (center.radius != null) continue;
        final radius = _circleRadius(path, center.coordinate, ellipsoid);
        if (radius == null) continue;
        center
          ..radius = radius
          // Ohne Farbe in der Datei hat die Linie die übliche.
          ..circleColor =
              line.color == center.color || line.color == drawnLineColor
              ? null
              : line.color;
        removeLine(line, withPoints: true);
        break;
      }
    }
  }

  int _merge(bool Function(Coordinate a, Coordinate b) close) {
    final groups = <List<DrawnPoint>>[];
    final left = [...points];
    while (left.isNotEmpty) {
      final first = left.removeAt(0);
      final group = [first];
      left.removeWhere((other) {
        if (!close(first.coordinate, other.coordinate)) return false;
        group.add(other);
        return true;
      });
      groups.add(group);
    }
    final before = points.length;
    _join(groups);
    return before - points.length;
  }

  void _join(Iterable<List<DrawnPoint>> groups) {
    final replaced = Map<DrawnPoint, DrawnPoint>.identity();
    for (final group in groups) {
      if (group.length < 2) continue;
      final first = group.first;
      first.coordinate = _middle([for (final point in group) point.coordinate]);
      for (final other in group.skip(1)) {
        replaced[other] = first;
        if (first.name.isEmpty) first.name = other.name;
        if (first.color == drawnPointColor) first.color = other.color;
        if (first.radius == null) {
          first
            ..radius = other.radius
            ..circleColor = other.circleColor;
        }
        first
          ..visible = first.visible || other.visible
          ..movable = first.movable && other.movable;
      }
    }
    if (replaced.isEmpty) return;
    points.removeWhere(replaced.containsKey);
    for (final line in lines) {
      for (var i = 0; i < line.points.length; i++) {
        line.points[i] = replaced[line.points[i]] ?? line.points[i];
      }
    }
    cleanLines();
  }
}

/// Mitte dicht beieinanderliegender Punkte, auch an der Datumsgrenze.
Coordinate _middle(List<Coordinate> list) {
  final first = list.first;
  if (list.every((c) => c == first)) return first;
  var latitude = 0.0, longitude = 0.0;
  for (final c in list) {
    latitude += c.latitude;
    longitude += normalizeLongitude(c.longitude - first.longitude);
  }
  return Coordinate(
    latitude / list.length,
    normalizeLongitude(first.longitude + longitude / list.length),
  );
}

/// Umkreis als geschlossene Linie, ein Punkt je Grad.
List<Coordinate> circlePath(
  Coordinate center,
  double radius, [
  Ellipsoid ellipsoid = Ellipsoid.wgs84,
]) {
  final path = [
    for (var bearing = 0; bearing < 360; bearing++)
      projectionVincenty(center, bearing.toDouble(), radius, ellipsoid),
  ];
  return [...path, path.first];
}

/// Ist [path] ein Kreis um [center]? Dann der Halbmesser, sonst `null`.
double? _circleRadius(
  List<Coordinate> path,
  Coordinate center,
  Ellipsoid ellipsoid,
) {
  if (path.length < 36) return null;
  double to(Coordinate c) => distanceBearing(center, c, ellipsoid).distance;

  var low = double.infinity, high = 0.0, sum = 0.0;
  for (final c in path) {
    final distance = to(c);
    low = min(low, distance);
    high = max(high, distance);
    sum += distance;
    if (high - low > high * 0.02) return null;
  }
  // Auch ein kurzer Bogen hat überall denselben Abstand.
  final quarter = path.length ~/ 4;
  final radius = sum / path.length;
  for (var i = 0; i < 2; i++) {
    final across = distanceBearing(
      path[i * quarter],
      path[i * quarter + path.length ~/ 2],
      ellipsoid,
    ).distance;
    if ((across - 2 * radius).abs() > 0.05 * radius) return null;
  }
  return radius;
}
