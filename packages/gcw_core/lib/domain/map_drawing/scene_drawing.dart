/// Die Karte eines Ergebnisses als eigene Karte: Danach lassen sich ihre
/// Punkte, Linien und Kreise bearbeiten.
library;

import '../../src/map_scene.dart';
import '../coordinates/geodesy.dart';
import 'map_drawing.dart';

/// [nameOf] und [colorOf] liefern Beschriftung und Farbe eines Punkts. Die
/// Punkte sind fest: Ein Ergebnis soll man nicht aus Versehen verschieben.
MapDrawing drawingOfScene(
  MapScene scene, {
  required String Function(MapPoint point) nameOf,
  required int Function(MapPoint point) colorOf,
  int lineColor = drawnLineColor,
  Ellipsoid ellipsoid = Ellipsoid.wgs84,
}) {
  final drawing = MapDrawing([
    for (final point in scene.points)
      DrawnPoint(
        point.coordinate,
        name: nameOf(point),
        color: colorOf(point),
        movable: false,
      ),
  ]);
  DrawnPoint hold(Coordinate coordinate) {
    final point = DrawnPoint(coordinate, visible: false, movable: false);
    drawing.points.add(point);
    return point;
  }

  // Kreise zuerst: Ihre Mitte darf noch zu keiner Linie gehören.
  final open = <List<Coordinate>>[];
  for (final MapLine(:path) in scene.lines) {
    if (path.length < 2) continue;
    if (path.length < 4 || !equalsCoordinate(path.first, path.last)) {
      open.add(path);
      continue;
    }
    final points = [for (final c in path.take(path.length - 1)) hold(c)];
    drawing.lines.add(DrawnLine([...points, points.first], color: lineColor));
  }
  drawing.restoreCircles(ellipsoid);
  for (final point in drawing.points) {
    if (point.radius != null) point.circleColor = lineColor;
  }

  final known = <Coordinate, DrawnPoint>{};
  for (final point in drawing.points) {
    known.putIfAbsent(point.coordinate, () => point);
  }
  DrawnPoint at(Coordinate c) => known.putIfAbsent(c, () => hold(c));
  for (final path in open) {
    final course = _courseOf(path, ellipsoid);
    drawing.lines.add(
      DrawnLine(
        course == null
            ? [for (final c in path) at(c)]
            : [at(path.first), at(path.last)],
        color: lineColor,
        course: course ?? Course.geodetic,
      ),
    );
  }
  return drawing..cleanLines();
}

/// Mit welcher Linie sich [path] aus Anfang und Ende ergibt; `null`, wenn mit
/// keiner.
Course? _courseOf(List<Coordinate> path, Ellipsoid ellipsoid) {
  if (path.length == 2) return Course.geodetic;
  for (final course in Course.values) {
    final own = course.line(path.first, path.last, ellipsoid).path;
    if (own.length != path.length) continue;
    if ([
      for (final i in [path.length ~/ 3, path.length ~/ 2])
        equalsCoordinate(own[i], path[i]),
    ].every((same) => same)) {
      return course;
    }
  }
  return null;
}
