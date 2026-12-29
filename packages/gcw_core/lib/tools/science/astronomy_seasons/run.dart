/// Beginn der Jahreszeiten: das Tool.
library;

import '../../../domain/astronomy/astronomy.dart';
import '../../../domain/astronomy/texts.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AstronomySeasonsTool extends CalcTool<AstronomySeasonsModel> {
  const AstronomySeasonsTool();

  @override
  ToolDefinition get definition => astronomySeasonsDefinition;

  @override
  AstronomySeasonsModel create(FieldValues values) =>
      (year: values.integer('year'), zone: values.choice('zone'));

  @override
  Result<ToolOutput> run(AstronomySeasonsModel model, RunContext ctx) {
    final points = [
      for (final (name, nearest) in const [
        ('perihelion', true),
        ('aphelion', false),
      ])
        (name: name, found: earthApsis(model.year, nearest: nearest)),
    ];
    return Ok(
      SectionsOutput([
        (
          labelKey: 'astronomy_seasons.starts',
          output: TableOutput(
            const ['astronomy_seasons.season', 'astronomy.time'],
            [
              for (final (quarter, name) in const [
                'spring',
                'summer',
                'autumn',
                'winter',
              ].indexed)
                [
                  'astronomy_seasons.$name',
                  timeText(seasonStart(model.year, quarter), model.zone),
                ],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
        for (final (:name, :found) in points)
          (
            labelKey: 'astronomy_seasons.$name',
            output: TableOutput(
              const ['astronomy.quantity', 'astronomy.value'],
              [
                ['astronomy.time', timeText(found.time, model.zone)],
                [
                  'astronomy_seasons.distance_km',
                  (found.distance * kilometersPerAu).toStringAsFixed(3),
                ],
                [
                  'astronomy_seasons.distance_au',
                  found.distance.toStringAsFixed(7),
                ],
              ],
              translatedColumns: const {0},
              sortTranslated: false,
            ),
          ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(AstronomySeasonsTool());
