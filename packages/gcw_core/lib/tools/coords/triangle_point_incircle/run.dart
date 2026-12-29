/// Inkreis eines Dreiecks aus Koordinaten: das Tool.
library;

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

final class TrianglePointIncircleTool
    extends CalcTool<TrianglePointIncircleModel> {
  const TrianglePointIncircleTool();

  @override
  ToolDefinition get definition => trianglePointIncircleDefinition;

  @override
  TrianglePointIncircleModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    TrianglePointIncircleModel model,
    RunContext ctx,
  ) async {
    final read = readTriangle(model.a, model.b, model.c);
    if (read case Err(:final error)) return Err(error);
    final triangle = (read as Ok<EllipsoidTriangle>).value;
    final circle = triangle.incircle;
    if (circle == null) return const Err(noTriangleResult);
    final (:center, :radius, :touchpoints) = circle;
    return Ok(
      SectionsOutput([
        (
          labelKey: 'triangle_point_incircle.center',
          output: CoordinateOutput(center),
        ),
        (
          labelKey: 'triangle.radius',
          output: lengthOutput(radius, model.unit, ctx),
        ),
        (
          labelKey: 'triangle.touchpoints',
          output: CoordinateListOutput(
            touchpoints,
            details: (labelKey: 'triangle.side', values: triangleSides),
          ),
        ),
        triangleMap(
          triangle,
          results: [
            MapPoint(
              center,
              'triangle_point_incircle.center',
              role: MapPointRole.result,
            ),
            for (final (i, point) in touchpoints.indexed)
              MapPoint(
                point,
                'triangle.touchpoint',
                number: i + 1,
                role: MapPointRole.result,
              ),
          ],
          lines: [circleLine(center, radius, triangle.ellipsoid)],
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TrianglePointIncircleTool());
