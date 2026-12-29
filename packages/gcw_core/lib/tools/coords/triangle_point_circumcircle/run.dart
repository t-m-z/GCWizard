/// Umkreis eines Dreiecks aus Koordinaten: das Tool.
library;

import '../../../domain/coordinates/center.dart';
import '../../../domain/coordinates/output.dart';
import '../../../src/map_scene.dart';
import '../../../domain/triangles/input_output.dart';
import '../../../domain/triangles/triangle.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TrianglePointCircumcircleTool
    extends CalcTool<TrianglePointCircumcircleModel> {
  const TrianglePointCircumcircleTool();

  @override
  ToolDefinition get definition => trianglePointCircumcircleDefinition;

  @override
  TrianglePointCircumcircleModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    TrianglePointCircumcircleModel model,
    RunContext ctx,
  ) async {
    final read = readTriangle(model.a, model.b, model.c);
    if (read case Err(:final error)) return Err(error);
    final triangle = (read as Ok<EllipsoidTriangle>).value;
    final EllipsoidTriangle(:a, :b, :c, :ellipsoid) = triangle;
    final (:center, :distance) = await centerOfThree(
      a,
      b,
      c,
      ellipsoid,
      checkpoint: ctx.checkpoint,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'triangle_point_circumcircle.center',
          output: CoordinateOutput(center),
        ),
        (
          labelKey: 'triangle.radius',
          output: lengthOutput(distance, model.unit, ctx),
        ),
        triangleMap(
          triangle,
          results: [
            MapPoint(
              center,
              'triangle_point_circumcircle.center',
              role: MapPointRole.result,
            ),
          ],
          lines: [circleLine(center, distance, ellipsoid)],
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TrianglePointCircumcircleTool());
