/// Punkt auf der anderen Seite der Erde: das Tool.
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

final class CoordsAntipodesTool extends CalcTool<CoordsAntipodesModel> {
  const CoordsAntipodesTool();

  @override
  ToolDefinition get definition => coordsAntipodesDefinition;

  @override
  CoordsAntipodesModel create(FieldValues values) =>
      (coordinate: values.coordinate('coordinate'));

  @override
  Result<ToolOutput> run(CoordsAntipodesModel model, RunContext ctx) =>
      model.coordinate.read().map((point) {
        final antipode = normalizeCoordinate(
          -point.latitude,
          point.longitude + 180,
        );
        return SectionsOutput([
          (
            labelKey: 'coords_antipodes.antipode',
            output: CoordinateOutput(antipode),
          ),
          (
            labelKey: 'result.map',
            output: MapOutput(
              MapScene(
                points: [
                  MapPoint(point, 'coords_antipodes.coordinate'),
                  MapPoint(
                    antipode,
                    'coords_antipodes.antipode',
                    role: MapPointRole.result,
                  ),
                ],
              ),
            ),
          ),
        ]);
      });
}

ToolEntry createEntry() => const ToolEntry(CoordsAntipodesTool());
