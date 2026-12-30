/// Dritte Ecke eines gleichseitigen Dreiecks: das Tool.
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

final class CoordsEquilateraltriangleTool
    extends CalcTool<CoordsEquilateraltriangleModel> {
  const CoordsEquilateraltriangleTool();

  @override
  ToolDefinition get definition => coordsEquilateraltriangleDefinition;

  @override
  CoordsEquilateraltriangleModel create(FieldValues values) =>
      (a: values.coordinate('a'), b: values.coordinate('b'));

  @override
  Future<Result<ToolOutput>> run(
    CoordsEquilateraltriangleModel model,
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
    final radius = distanceBearing(a, b, ellipsoid).distance;
    final points =
        intersectCircles(
          (center: a, radius: radius),
          (center: b, radius: radius),
          ellipsoid,
        ) ??
        const <Coordinate>[];
    if (points.isEmpty) return const Err(AppException('error_no_intersection'));
    return Ok(
      pointsOutput(
        points,
        labelKey: 'coords_equilateraltriangle.corner',
        inputs: [
          MapPoint(a, 'coords_equilateraltriangle.a'),
          MapPoint(b, 'coords_equilateraltriangle.b'),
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

ToolEntry createEntry() => const ToolEntry(CoordsEquilateraltriangleTool());
