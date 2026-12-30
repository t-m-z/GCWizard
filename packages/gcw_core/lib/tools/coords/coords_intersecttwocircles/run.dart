/// Schnittpunkte zweier Kreise: das Tool.
library;

import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/intersections.dart';
import '../../../domain/coordinates/output.dart';
import '../../../domain/measures/measures.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsIntersecttwocirclesTool
    extends CalcTool<CoordsIntersecttwocirclesModel> {
  const CoordsIntersecttwocirclesTool();

  @override
  ToolDefinition get definition => coordsIntersecttwocirclesDefinition;

  @override
  CoordsIntersecttwocirclesModel create(FieldValues values) => (
    a: values.coordinate('a'),
    radiusA: values.decimal('radius_a'),
    b: values.coordinate('b'),
    radiusB: values.decimal('radius_b'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsIntersecttwocirclesModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.a, model.b]);
    if (read case Err(:final error)) return Err(error);
    final [a, b] = (read as Ok<List<Coordinate>>).value;
    final negative = negativeValue({
      'radius_a': model.radiusA,
      'radius_b': model.radiusB,
    });
    if (negative != null) return Err(negative);
    final factor = lengthUnit(model.unit, ctx).factor;
    final ellipsoid = model.a.ellipsoid;
    final circleA = (center: a, radius: model.radiusA * factor);
    final circleB = (center: b, radius: model.radiusB * factor);
    final points = intersectCircles(circleA, circleB, ellipsoid);
    if (points == null) {
      return const Err(AppException('error_circles_identical'));
    }
    if (points.isEmpty) return const Err(AppException('error_no_intersection'));
    return Ok(
      pointsOutput(
        points,
        labelKey: 'intersections.point',
        inputs: [
          MapPoint(a, 'coords_intersecttwocircles.a'),
          MapPoint(b, 'coords_intersecttwocircles.b'),
        ],
        lines: [
          for (final (:center, :radius) in [circleA, circleB])
            circleLine(center, radius, ellipsoid),
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsIntersecttwocirclesTool());
