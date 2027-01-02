/// Kurze Plus Codes: ergänzt einen kurzen Code mit einem Ort in der Nähe und
/// kürzt einen vollen.
library;

import '../../../domain/coordinates/formats/geocodes.dart';
import '../../../src/coords.dart';
import '../../../src/fields.dart';
import '../../../src/map_scene.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordsShortpluscodeTool extends CalcTool<CoordsShortpluscodeModel> {
  const CoordsShortpluscodeTool();

  @override
  ToolDefinition get definition => coordsShortpluscodeDefinition;

  @override
  CoordsShortpluscodeModel create(FieldValues values) =>
      (code: values.text('code'), near: values.coordinate('near'));

  @override
  Result<ToolOutput> run(CoordsShortpluscodeModel model, RunContext ctx) {
    final Coordinate near;
    switch (model.near.read()) {
      case Ok(:final value):
        near = value;
      case Err(:final error):
        return Err(error);
    }
    // Kartendienste hängen den Ort an: „GCM5+9G Berlin“.
    final code = model.code
        .split(RegExp(r'[\s,;]+'))
        .firstWhere((part) => part.contains('+'), orElse: () => model.code);
    final full = completePlusCode(code, near);
    final place = full == null
        ? null
        : parseOpenLocationCode(full, const CoordinateOptions(), whole: true);
    if (full == null || place == null) {
      return const Err(
        AppException('error_coords_shortpluscode', fields: {'field': 'code'}),
      );
    }
    final short = shortenPlusCode(full, near);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'coords_shortpluscode.place',
          output: CoordinateOutput(place),
        ),
        (labelKey: 'coords_shortpluscode.full', output: TextOutput(full)),
        (
          labelKey: 'coords_shortpluscode.short',
          output: TextOutput(
            short ?? full,
            noticeKey: short != null
                ? null
                : full.contains('0')
                ? 'coords_shortpluscode.area'
                : 'coords_shortpluscode.far',
          ),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                MapPoint(near, 'coords_shortpluscode.near'),
                MapPoint(
                  place,
                  'coords_shortpluscode.place',
                  role: MapPointRole.result,
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CoordsShortpluscodeTool());
