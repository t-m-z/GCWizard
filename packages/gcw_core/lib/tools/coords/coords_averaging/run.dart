/// Mittelwert mehrerer Standortmessungen: das Tool.
library;

import '../../../domain/coordinates/averaging.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/output.dart';
import '../../../src/coords.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsAveragingTool extends CalcTool<CoordsAveragingModel> {
  const CoordsAveragingTool();

  @override
  ToolDefinition get definition => coordsAveragingDefinition;

  @override
  CoordsAveragingModel create(FieldValues values) => (
    measurements: values.text('measurements'),
    ellipsoid: values.ellipsoid('ellipsoid'),
  );

  @override
  Result<ToolOutput> run(CoordsAveragingModel model, RunContext ctx) {
    final ellipsoid = model.ellipsoid;
    final measurements = <Measurement>[];
    for (final line in model.measurements.split(RegExp(r'[\r\n]+'))) {
      if (line.trim().isEmpty) continue;
      final measurement = _read(
        line,
        ctx.catalogs.coordinateFormats,
        ellipsoid,
      );
      if (measurement == null) {
        return Err(
          AppException(
            'error_coords_averaging_line',
            fields: {'field': 'measurements', 'line': line.trim()},
          ),
        );
      }
      measurements.add(measurement);
    }
    final (:point, :accuracy) = averageMeasurements(measurements, ellipsoid);
    return Ok(
      SectionsOutput([
        (labelKey: 'coords_averaging.average', output: CoordinateOutput(point)),
        (
          labelKey: 'coords_averaging.accuracy',
          output: lengthOutput(accuracy, 'meter', ctx),
        ),
        (
          labelKey: 'coords_averaging.count',
          output: NumberOutput(measurements.length),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                for (final (i, measurement) in measurements.indexed)
                  MapPoint(
                    measurement.point,
                    'coords_averaging.measurement',
                    number: i + 1,
                  ),
                MapPoint(
                  point,
                  'coords_averaging.average',
                  role: MapPointRole.result,
                ),
              ],
              lines: [circleLine(point, accuracy, ellipsoid)],
            ),
          ),
        ),
      ]),
    );
  }

  /// `Koordinate; Genauigkeit in Metern`
  static Measurement? _read(
    String line,
    List<CoordinateFormatInfo> formats,
    Ellipsoid ellipsoid,
  ) {
    final end = line.lastIndexOf(';');
    if (end < 0) return null;
    final point = readCoordinateText(
      line.substring(0, end),
      formats,
      ellipsoid,
    );
    final accuracy = double.tryParse(
      line.substring(end + 1).trim().replaceAll(',', '.'),
    );
    if (point == null || accuracy == null || !accuracy.isFinite || accuracy < 0)
      return null;
    return (point: point, accuracy: accuracy);
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsAveragingTool());
