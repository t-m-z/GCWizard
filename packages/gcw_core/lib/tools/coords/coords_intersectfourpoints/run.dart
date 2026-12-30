/// Schnittpunkt zweier Linien durch je zwei Punkte: das Tool.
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

final class CoordsIntersectfourpointsTool
    extends CalcTool<CoordsIntersectfourpointsModel> {
  const CoordsIntersectfourpointsTool();

  @override
  ToolDefinition get definition => coordsIntersectfourpointsDefinition;

  @override
  CoordsIntersectfourpointsModel create(FieldValues values) => (
    a1: values.coordinate('a1'),
    a2: values.coordinate('a2'),
    b1: values.coordinate('b1'),
    b2: values.coordinate('b2'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsIntersectfourpointsModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.a1, model.a2, model.b1, model.b2]);
    if (read case Err(:final error)) return Err(error);
    final [a1, a2, b1, b2] = (read as Ok<List<Coordinate>>).value;
    final ellipsoid = model.a1.ellipsoid;
    for (final (from, to, field) in [(a1, a2, 'a2'), (b1, b2, 'b2')]) {
      if (equalsCoordinate(from, to)) {
        return Err(
          AppException('error_points_equal', fields: {'field': field}),
        );
      }
    }
    final point = intersectGeodesics(
      (start: a1, bearing: distanceBearing(a1, a2, ellipsoid).bearingAToB),
      (start: b1, bearing: distanceBearing(b1, b2, ellipsoid).bearingAToB),
      ellipsoid,
    );
    if (point == null) return const Err(AppException('error_lines_coincide'));
    return Ok(
      pointsOutput(
        [point],
        labelKey: 'intersections.point',
        inputs: [
          MapPoint(a1, 'coords_intersectfourpoints.a1'),
          MapPoint(a2, 'coords_intersectfourpoints.a2'),
          MapPoint(b1, 'coords_intersectfourpoints.b1'),
          MapPoint(b2, 'coords_intersectfourpoints.b2'),
        ],
        lines: [
          Course.geodetic.line(a1, a2, ellipsoid),
          Course.geodetic.line(b1, b2, ellipsoid),
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsIntersectfourpointsTool());
