/// Rückwärtseinschnitt: das Tool.
library;

import '../../../domain/coordinates/course.dart';
import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/output.dart';
import '../../../domain/coordinates/resection.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsResectionTool extends CalcTool<CoordsResectionModel> {
  const CoordsResectionTool();

  @override
  ToolDefinition get definition => coordsResectionDefinition;

  @override
  CoordsResectionModel create(FieldValues values) => (
    a: values.coordinate('a'),
    angleAB: values.decimal('angle_ab'),
    b: values.coordinate('b'),
    angleBC: values.decimal('angle_bc'),
    c: values.coordinate('c'),
  );

  @override
  Future<Result<ToolOutput>> run(
    CoordsResectionModel model,
    RunContext ctx,
  ) async {
    final read = readCoordinates([model.a, model.b, model.c]);
    if (read case Err(:final error)) return Err(error);
    final [a, b, c] = (read as Ok<List<Coordinate>>).value;
    if (equalsCoordinate(a, b)) return _equal('b');
    if (equalsCoordinate(a, c) || equalsCoordinate(b, c)) return _equal('c');
    final ellipsoid = model.a.ellipsoid;
    final found = await resection(
      a,
      model.angleAB,
      b,
      model.angleBC,
      c,
      ellipsoid,
      checkpoint: ctx.checkpoint,
    );
    if (found.isEmpty)
      return const Err(AppException('error_coords_resection_none'));
    // Weitere Lösungen liegen auf der anderen Seite der Erde.
    final points = found.take(2).toList();
    return Ok(
      pointsOutput(
        points,
        labelKey: 'coords_resection.position',
        inputs: [
          MapPoint(a, 'coords_resection.a'),
          MapPoint(b, 'coords_resection.b'),
          MapPoint(c, 'coords_resection.c'),
        ],
        lines: [
          for (final point in points)
            for (final target in [a, b, c])
              Course.geodetic.line(point, target, ellipsoid),
        ],
      ),
    );
  }

  static Result<ToolOutput> _equal(String field) => Err(
    AppException('error_coords_resection_equal', fields: {'field': field}),
  );
}

ToolEntry createEntry() => const ToolEntry(CoordsResectionTool());
