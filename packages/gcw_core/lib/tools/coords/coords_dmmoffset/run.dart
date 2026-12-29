/// Zahlen auf die Minuten einer Koordinate addieren: das Tool.
library;

import '../../../src/coordinate.dart';
import '../../../src/map_scene.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsDmmoffsetTool extends CalcTool<CoordsDmmoffsetModel> {
  const CoordsDmmoffsetTool();

  @override
  ToolDefinition get definition => coordsDmmoffsetDefinition;

  @override
  CoordsDmmoffsetModel create(FieldValues values) => (
    start: values.coordinate('start'),
    latitude: values.integer('latitude'),
    longitude: values.integer('longitude'),
  );

  @override
  Result<ToolOutput> run(CoordsDmmoffsetModel model, RunContext ctx) =>
      model.start.read().map((start) {
        final end = normalizeCoordinate(
          _add(start.latitude, model.latitude),
          _add(start.longitude, model.longitude),
        );
        return SectionsOutput([
          (labelKey: 'coords_dmmoffset.end', output: CoordinateOutput(end)),
          (
            labelKey: 'result.map',
            output: MapOutput(
              MapScene(
                points: [
                  MapPoint(start, 'coords_dmmoffset.start'),
                  MapPoint(
                    end,
                    'coords_dmmoffset.end',
                    role: MapPointRole.result,
                  ),
                ],
                lines: [
                  MapLine([start, end]),
                ],
              ),
            ),
          ),
        ]);
      });

  /// Addiert Tausendstelminuten zur Zahl, wie sie da steht: Bei Süd und West
  /// führt ein positiver Wert weiter nach Süden und Westen.
  static double _add(double degrees, int offset) =>
      degrees + (degrees < 0 ? -offset : offset) / 60000;
}

ToolEntry createEntry() => const ToolEntry(CoordsDmmoffsetTool());
