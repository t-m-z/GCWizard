/// Kartenansicht: das Tool. Es listet auf, was auf der Karte ist; zeichnen und
/// bearbeiten kann sie die View in der App.
library;

import '../../../domain/map_drawing/drawing_import.dart';
import '../../../src/coords.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsOpenmapTool extends CalcTool<CoordsOpenmapModel> {
  const CoordsOpenmapTool();

  @override
  ToolDefinition get definition => coordsOpenmapDefinition;

  @override
  CoordsOpenmapModel create(FieldValues values) =>
      (content: values.text('content'));

  @override
  Result<ToolOutput> run(CoordsOpenmapModel model, RunContext ctx) {
    final formats = ctx.catalogs.coordinateFormats;
    final drawing =
        readDrawingText(model.content) ??
        readDrawnCoordinates(model.content, formats);
    if (drawing == null) {
      return const Err(
        AppException('error_coords_openmap_data', fields: {'field': 'content'}),
      );
    }
    CoordinateFormatInfo formatOf(DrawnPoint point) => formats.firstWhere(
      (format) => format.key == point.format,
      orElse: () => formats.firstWhere((format) => format.key == 'coords_dmm'),
    );
    String meters(double value) => value.toStringAsFixed(2);
    final numbers = Map<DrawnPoint, int>.identity();
    for (final (i, point) in drawing.points.indexed) {
      numbers[point] = i + 1;
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'coords_openmap.points',
          output: TableOutput(
            const [
              'coords_openmap.number',
              'coords_openmap.name',
              'coords_openmap.coordinate',
              'coords_openmap.radius_m',
            ],
            [
              for (final point in drawing.points)
                [
                  '${numbers[point]}',
                  point.name,
                  formatOf(point)
                      .format(point.coordinate, formatOf(point).options()),
                  if (point.radius case final radius?) meters(radius) else '',
                ],
            ],
          ),
        ),
        if (drawing.lines.isNotEmpty)
          (
            labelKey: 'coords_openmap.lines',
            output: TableOutput(
              const [
                'coords_openmap.number',
                'coords_openmap.line_points',
                'coords_openmap.length_m',
              ],
              [
                for (final (i, line) in drawing.lines.indexed)
                  [
                    '${i + 1}',
                    [for (final point in line.points) numbers[point]].join('-'),
                    meters(line.length()),
                  ],
              ],
            ),
          ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsOpenmapTool());
