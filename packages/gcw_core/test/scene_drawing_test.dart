import 'dart:io';

import 'package:gcw_core/domain/coordinates/output.dart' show circleLine;
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

const _a = Coordinate(52.5, 13.4), _b = Coordinate(52.6, 13.6);
const _c = Coordinate(48, 9);

MapDrawing _draw(
  List<MapLine> lines, {
  List<Coordinate> points = const [_a, _b],
  Ellipsoid ellipsoid = Ellipsoid.wgs84,
}) => drawingOfScene(
  MapScene(
    points: [
      for (final (i, point) in points.indexed)
        MapPoint(point, 'x', number: i, role: MapPointRole.result),
    ],
    lines: lines,
  ),
  nameOf: (point) => 'P${point.number}',
  colorOf: (_) => 0x068C00,
  ellipsoid: ellipsoid,
);

void main() {
  test('Punkte behalten Namen und Farbe und sind fest', () {
    final point = _draw([]).points.first;
    expect(point.name, 'P0');
    expect(point.color, 0x068C00);
    expect(point.movable, isFalse);
    expect(point.visible, isTrue);
  });

  for (final course in Course.values) {
    test(
      '${course.name}: Linie zwischen den Punkten statt Zwischenpunkten',
      () {
        final drawing = _draw([course.line(_a, _b, Ellipsoid.wgs84)]);
        expect(drawing.points, hasLength(2));
        final line = drawing.lines.single;
        expect(line.points, drawing.points);
        expect(line.course, course);
      },
    );
  }

  test('Linie ohne Punkt am Ende bekommt einen unsichtbaren', () {
    final drawing = _draw([
      Course.geodetic.line(_a, _c, Ellipsoid.wgs84),
      Course.geodetic.line(_c, _b, Ellipsoid.wgs84),
    ]);
    expect(drawing.points, hasLength(3));
    expect(drawing.points.last.visible, isFalse);
    expect(drawing.lines[0].points.last, same(drawing.lines[1].points.first));
  });

  test('andere Linien behalten alle Zwischenpunkte', () {
    final line = _draw([
      const MapLine([_a, _c, _b]),
    ]).lines.single;
    expect([for (final p in line.points) p.coordinate], [_a, _c, _b]);
  });

  test('Kreise werden Umkreise, auch wenn die Mitte an einer Linie liegt', () {
    final bessel = Ellipsoid.tryParse('Bessel 1841')!;
    for (final ellipsoid in [Ellipsoid.wgs84, bessel]) {
      for (final radius in [161.0, 100000.0, 5000000.0]) {
        final drawing = _draw([
          Course.geodetic.line(_a, _b, ellipsoid),
          circleLine(_a, radius, ellipsoid),
          circleLine(_b, 500, ellipsoid),
        ], ellipsoid: ellipsoid);
        expect(drawing.points, hasLength(2));
        expect(drawing.points[0].radius, closeTo(radius, 0.001));
        expect(drawing.points[0].shownCircleColor, drawnLineColor);
        expect(drawing.points[1].radius, closeTo(500, 0.001));
        expect(drawing.lines, hasLength(1));
      }
    }
  });

  test('zweiter Kreis um denselben Punkt bleibt eine Linie', () {
    final drawing = _draw([
      circleLine(_a, 100, Ellipsoid.wgs84),
      circleLine(_a, 200, Ellipsoid.wgs84),
    ]);
    expect(drawing.points.first.radius, isNotNull);
    expect(drawing.lines, hasLength(1));
  });

  test('das Werkzeug „Karte“ liest die Karte wieder', () {
    final drawing = _draw([circleLine(_a, 161, Ellipsoid.wgs84)]);
    final read = readDrawingText(writeDrawing(drawing))!;
    expect(read.points, hasLength(2));
    expect(read.points.first.radius, closeTo(161, 0.001));
  });

  test('Jedes Tool mit Karte im Ergebnis darf „Karte“ öffnen (TOOL-051)', () {
    final shows = RegExp(
      r'MapOutput\(|MapScene\(|pointsOutput\(|triangles/input_output',
    );
    final tools = [
      for (final definition in toolDefinitions)
        if (Directory('lib/tools/${definition.category}/${definition.id}')
            case final folder when folder.existsSync())
          if (folder
              .listSync(recursive: true)
              .whereType<File>()
              .any(
                (file) =>
                    file.path.endsWith('.dart') &&
                    shows.hasMatch(file.readAsStringSync()),
              ))
            definition,
    ];
    expect(tools, isNotEmpty);
    expect([
      for (final definition in tools)
        if (!definition.opensTools.contains('coords_openmap')) definition.id,
    ], isEmpty);
  });
}
