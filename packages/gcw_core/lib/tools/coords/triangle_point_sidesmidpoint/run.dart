/// Seitenmitten eines Dreiecks aus Koordinaten: das Tool.
library;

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

final class TrianglePointSidesmidpointTool
    extends CalcTool<TrianglePointSidesmidpointModel> {
  const TrianglePointSidesmidpointTool();

  @override
  ToolDefinition get definition => trianglePointSidesmidpointDefinition;

  @override
  TrianglePointSidesmidpointModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
  );

  @override
  Future<Result<ToolOutput>> run(
    TrianglePointSidesmidpointModel model,
    RunContext ctx,
  ) async {
    final read = readTriangle(model.a, model.b, model.c);
    if (read case Err(:final error)) return Err(error);
    final triangle = (read as Ok<EllipsoidTriangle>).value;
    final midpoints = triangle.midpoints;
    return Ok(
      SectionsOutput([
        (
          labelKey: 'triangle_point_sidesmidpoint.midpoints',
          output: CoordinateListOutput(
            midpoints,
            details: (labelKey: 'triangle.side', values: triangleSides),
          ),
        ),
        triangleMap(
          triangle,
          results: [
            for (final (i, point) in midpoints.indexed)
              MapPoint(
                point,
                'triangle_point_sidesmidpoint.midpoint',
                number: i + 1,
                role: MapPointRole.result,
              ),
          ],
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TrianglePointSidesmidpointTool());
