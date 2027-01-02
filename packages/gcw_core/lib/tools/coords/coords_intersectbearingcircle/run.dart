/// Schnittpunkte einer Linie mit einem Kreis: das Tool.
library;

import '../../../domain/coordinates/course.dart';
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

final class CoordsIntersectbearingcircleTool
    extends CalcTool<CoordsIntersectbearingcircleModel> {
  const CoordsIntersectbearingcircleTool();

  @override
  ToolDefinition get definition => coordsIntersectbearingcircleDefinition;

  @override
  CoordsIntersectbearingcircleModel create(FieldValues values) => (
    start: values.coordinate('start'),
    bearing: values.decimal('bearing'),
    center: values.coordinate('center'),
    radius: values.decimal('radius'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsIntersectbearingcircleModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.start, model.center]);
    if (read case Err(:final error)) return Err(error);
    final [start, center] = (read as Ok<List<Coordinate>>).value;
    final negative = negativeValue({'radius': model.radius});
    if (negative != null) return Err(negative);
    final factor = lengthUnit(model.unit, ctx).factor;
    final ellipsoid = model.start.ellipsoid;
    final radius = model.radius * factor;
    final points = intersectGeodesicAndCircle(
      (start: start, bearing: model.bearing),
      (center: center, radius: radius),
      ellipsoid,
    );
    // Trifft die Linie nicht, reicht sie auf der Karte am Kreis vorbei.
    final reach = distanceBearing(start, center, ellipsoid).distance + radius;
    final ends = points.isEmpty
        ? [projection(start, model.bearing, reach, ellipsoid)]
        : points;
    return Ok(
      pointsOutput(
        points,
        labelKey: 'intersections.point',
        inputs: [
          MapPoint(start, 'coords_intersectbearingcircle.start'),
          MapPoint(center, 'coords_intersectbearingcircle.center'),
        ],
        lines: [
          for (final end in ends) Course.geodetic.line(start, end, ellipsoid),
          circleLine(center, radius, ellipsoid),
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsIntersectbearingcircleTool());
