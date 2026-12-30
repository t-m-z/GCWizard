/// Schnittpunkte dreier Kreise: das Tool.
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

final class CoordsIntersectthreecirclesTool
    extends CalcTool<CoordsIntersectthreecirclesModel> {
  const CoordsIntersectthreecirclesTool();

  @override
  ToolDefinition get definition => coordsIntersectthreecirclesDefinition;

  @override
  CoordsIntersectthreecirclesModel create(FieldValues values) => (
    a: values.coordinate('a'),
    radiusA: values.decimal('radius_a'),
    b: values.coordinate('b'),
    radiusB: values.decimal('radius_b'),
    c: values.coordinate('c'),
    radiusC: values.decimal('radius_c'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsIntersectthreecirclesModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.a, model.b, model.c]);
    if (read case Err(:final error)) return Err(error);
    final [a, b, c] = (read as Ok<List<Coordinate>>).value;
    final negative = negativeValue({
      'radius_a': model.radiusA,
      'radius_b': model.radiusB,
      'radius_c': model.radiusC,
    });
    if (negative != null) return Err(negative);
    final factor = lengthUnit(model.unit, ctx).factor;
    final ellipsoid = model.a.ellipsoid;
    final circles = [
      (center: a, radius: model.radiusA * factor),
      (center: b, radius: model.radiusB * factor),
      (center: c, radius: model.radiusC * factor),
    ];
    // Schnittpunkte je zweier Kreise; die Abweichung ist der Abstand zum Rand
    // des dritten.
    final found = <({Coordinate point, double deviation})>[];
    for (final (i, j, k) in const [(0, 1, 2), (0, 2, 1), (1, 2, 0)]) {
      final points = intersectCircles(circles[i], circles[j], ellipsoid);
      if (points == null) {
        return const Err(AppException('error_circles_identical'));
      }
      for (final point in points) {
        final (:center, :radius) = circles[k];
        final distance = distanceBearing(center, point, ellipsoid).distance;
        found.add((point: point, deviation: (distance - radius).abs()));
      }
    }
    if (found.isEmpty) return const Err(AppException('error_no_intersection'));
    found.sort((x, y) => x.deviation.compareTo(y.deviation));
    return Ok(
      pointsOutput(
        [for (final (:point, deviation: _) in found) point],
        labelKey: 'intersections.point',
        details: (
          labelKey: 'coords_intersectthreecircles.deviation',
          values: [
            for (final (point: _, :deviation) in found)
              lengthOutput(deviation, model.unit, ctx).display,
          ],
        ),
        inputs: [
          MapPoint(a, 'coords_intersectthreecircles.a'),
          MapPoint(b, 'coords_intersectthreecircles.b'),
          MapPoint(c, 'coords_intersectthreecircles.c'),
        ],
        lines: [
          for (final (:center, :radius) in circles)
            circleLine(center, radius, ellipsoid),
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsIntersectthreecirclesTool());
