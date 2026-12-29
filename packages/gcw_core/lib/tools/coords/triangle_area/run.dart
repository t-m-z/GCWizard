/// Fläche eines Dreiecks aus Koordinaten: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../domain/triangles/input_output.dart';
import '../../../domain/triangles/triangle.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TriangleAreaTool extends CalcTool<TriangleAreaModel> {
  const TriangleAreaTool();

  @override
  ToolDefinition get definition => triangleAreaDefinition;

  @override
  TriangleAreaModel create(FieldValues values) => (
    a: values.coordinate('a'),
    b: values.coordinate('b'),
    c: values.coordinate('c'),
    unit: values.unit('unit'),
  );

  @override
  Future<Result<ToolOutput>> run(
    TriangleAreaModel model,
    RunContext ctx,
  ) async {
    final read = readTriangle(model.a, model.b, model.c);
    if (read case Err(:final error)) return Err(error);
    final triangle = (read as Ok<EllipsoidTriangle>).value;
    return Ok(
      SectionsOutput([
        (
          labelKey: 'triangle_area.area',
          output: measureOutput(triangle.area, unitOf(ctx, 'area', model.unit)),
        ),
        triangleMap(triangle),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TriangleAreaTool());
