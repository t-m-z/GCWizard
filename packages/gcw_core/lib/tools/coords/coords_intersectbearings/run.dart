/// Schnittpunkt zweier Linien aus Startpunkt und Peilung: das Tool.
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

final class CoordsIntersectbearingsTool
    extends CalcTool<CoordsIntersectbearingsModel> {
  const CoordsIntersectbearingsTool();

  @override
  ToolDefinition get definition => coordsIntersectbearingsDefinition;

  @override
  CoordsIntersectbearingsModel create(FieldValues values) => (
    a: values.coordinate('a'),
    bearingA: values.decimal('bearing_a'),
    b: values.coordinate('b'),
    bearingB: values.decimal('bearing_b'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsIntersectbearingsModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.a, model.b]);
    if (read case Err(:final error)) return Err(error);
    final [a, b] = (read as Ok<List<Coordinate>>).value;
    final ellipsoid = model.a.ellipsoid;
    final point = intersectGeodesics(
      (start: a, bearing: model.bearingA),
      (start: b, bearing: model.bearingB),
      ellipsoid,
    );
    if (point == null) return const Err(AppException('error_lines_coincide'));
    return Ok(
      pointsOutput(
        [point],
        labelKey: 'intersections.point',
        inputs: [
          MapPoint(a, 'coords_intersectbearings.a'),
          MapPoint(b, 'coords_intersectbearings.b'),
        ],
        lines: [
          Course.geodetic.line(a, point, ellipsoid),
          Course.geodetic.line(b, point, ellipsoid),
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsIntersectbearingsTool());
