/// Eigener Standort aus den Peilungen zu zwei bekannten Punkten: das Tool.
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

final class CoordsCrossbearingTool extends CalcTool<CoordsCrossbearingModel> {
  const CoordsCrossbearingTool();

  @override
  ToolDefinition get definition => coordsCrossbearingDefinition;

  @override
  CoordsCrossbearingModel create(FieldValues values) => (
    a: values.coordinate('a'),
    bearingA: values.decimal('bearing_a'),
    b: values.coordinate('b'),
    bearingB: values.decimal('bearing_b'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsCrossbearingModel model,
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
    final point = await crossBearing(
      a,
      model.bearingA,
      b,
      model.bearingB,
      ellipsoid,
      checkpoint: ctx.checkpoint,
    );
    if (point == null) return const Err(AppException('error_no_intersection'));
    return Ok(
      pointsOutput(
        [point],
        labelKey: 'coords_crossbearing.position',
        inputs: [
          MapPoint(a, 'coords_crossbearing.a'),
          MapPoint(b, 'coords_crossbearing.b'),
        ],
        lines: [
          Course.geodetic.line(point, a, ellipsoid),
          Course.geodetic.line(point, b, ellipsoid),
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsCrossbearingTool());
