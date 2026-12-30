/// Koordinatenformat: Parsen über die Formatliste (TL-116–119, EXT-022).
///
/// Auf Wunsch stehen darunter eine Tabelle mit allen Formaten, jedes mit seinem
/// üblichen Untertyp, und eine Karte.
///
/// Das Tool kennt kein einziges Format beim Namen: Der Kern hat das gewählte
/// Format schon geprüft, die App zeigt das Ergebnis in jedem anderen.
library;

import '../../../src/fields.dart';
import '../../../src/map_scene.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordinateFormatTool extends CalcTool<CoordinateModel> {
  const CoordinateFormatTool();

  @override
  ToolDefinition get definition => coordinateFormatDefinition;

  @override
  CoordinateModel create(FieldValues values) =>
      CoordinateModel(values.coordinate('input'), all: values.flag('all'));

  @override
  Result<ToolOutput> run(CoordinateModel model, RunContext ctx) => switch (model
      .input
      .read()) {
    Ok(:final value) when model.all => Ok(
      SectionsOutput([
        (labelKey: 'coordinate_format.result', output: CoordinateOutput(value)),
        (
          labelKey: 'coordinate_format.all_result',
          output: TableOutput(
            const ['coord.format', 'coordinate_format.input'],
            [
              for (final format in ctx.catalogs.coordinateFormats)
                [
                  format.titleKey,
                  format.format(
                    value,
                    format.options(null, model.input.ellipsoid),
                  ),
                ],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(points: [MapPoint(value, 'coordinate_format.input')]),
          ),
        ),
      ]),
    ),
    Ok(:final value) => Ok(CoordinateOutput(value)),
    Err(:final error) => Err(error),
  };
}

ToolEntry createEntry() => const ToolEntry(CoordinateFormatTool());
