/// Dritter Punkt aus zwei Punkten und den Winkeln dort: das Tool.
library;

import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/intersections.dart';
import '../../../domain/coordinates/output.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsIntersectionTool extends CalcTool<CoordsIntersectionModel> {
  const CoordsIntersectionTool();

  @override
  ToolDefinition get definition => coordsIntersectionDefinition;

  @override
  CoordsIntersectionModel create(FieldValues values) => (
    a: values.coordinate('a'),
    angleA: values.decimal('angle_a'),
    b: values.coordinate('b'),
    angleB: values.decimal('angle_b'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsIntersectionModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.a, model.b]);
    if (read case Err(:final error)) return Err(error);
    final [a, b] = (read as Ok<List<Coordinate>>).value;
    final ellipsoid = model.a.ellipsoid;
    if (equalsCoordinate(a, b)) {
      return const Err(
        AppException('error_points_equal', fields: {'field': 'b'}),
      );
    }
    final base = distanceBearing(a, b, ellipsoid);
    final points = <Coordinate>[];
    // Auf jeder Seite der Strecke liegt eine Lösung.
    for (final side in [1, -1]) {
      final point = intersectGeodesics(
        (start: a, bearing: base.bearingAToB + side * model.angleA),
        (start: b, bearing: base.bearingBToA - side * model.angleB),
        ellipsoid,
      );
      if (point == null) return const Err(AppException('error_lines_coincide'));
      points.add(point);
    }
    return Ok(
      pointsOutput(
        points,
        labelKey: 'intersections.point',
        inputs: [
          MapPoint(a, 'coords_intersection.a'),
          MapPoint(b, 'coords_intersection.b'),
        ],
        lines: [
          Course.geodetic.line(a, b, ellipsoid),
          for (final point in points) ...[
            Course.geodetic.line(a, point, ellipsoid),
            Course.geodetic.line(b, point, ellipsoid),
          ],
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsIntersectionTool());
