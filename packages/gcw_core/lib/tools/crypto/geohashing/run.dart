/// Geohashing nach xkcd: das Tool.
library;

import '../../../domain/measures/measures.dart' show negativeValue;
import '../../../src/map_scene.dart';
import 'logic/geohash.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class GeohashingTool extends CalcTool<GeohashingModel> {
  const GeohashingTool();

  @override
  ToolDefinition get definition => geohashingDefinition;

  @override
  GeohashingModel create(FieldValues values) => (
    field: values.coordinate('field'),
    date: values.dateTime('date'),
    dowJones: values.decimal('dow_jones'),
  );

  @override
  Result<ToolOutput> run(GeohashingModel model, RunContext ctx) {
    final GeohashingModel(:date, :dowJones) = model;
    final error = negativeValue({'dow_jones': dowJones});
    if (error != null) return Err(error);
    return model.field.read().map((field) {
      final source = (
        labelKey: 'geohashing.source',
        output: TextOutput(isoDate(dowJonesDate(date, field.longitude))),
      );
      if (dowJones == 0) return SectionsOutput([source]);
      final point = geohash(date, dowJones, field);
      return SectionsOutput([
        (labelKey: 'geohashing.point', output: CoordinateOutput(point)),
        source,
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                MapPoint(point, 'geohashing.point', role: MapPointRole.result),
              ],
            ),
          ),
        ),
      ]);
    });
  }
}

ToolEntry createEntry() => const ToolEntry(GeohashingTool());
