/// Hitzeindex: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../domain/weather/weather.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class HeatIndexTool extends CalcTool<HeatIndexModel> {
  const HeatIndexTool();

  @override
  ToolDefinition get definition => heatIndexDefinition;

  @override
  HeatIndexModel create(FieldValues values) => (
    temperature: values.decimal('temperature'),
    unit: values.unit('temperature_unit'),
    humidity: values.decimal('humidity'),
    outputUnit: values.unit('output_unit'),
  );

  @override
  Result<ToolOutput> run(HeatIndexModel model, RunContext ctx) =>
      air(ctx, model.temperature, model.unit, model.humidity).map((air) {
        final value = heatIndex(air);
        final unit = unitOf(ctx, 'temperature', model.outputUnit);
        final limits = [
          if (air.celsius < 27) 'heatindex.low_temperature',
          if (air.humidity < 40) 'heatindex.low_humidity',
        ];
        return weatherOutput('heatindex.result', measureOutput(value, unit), [
          if (limits.isEmpty)
            weatherHint(value, 'heatindex.index_white', const [
              (27, 'heatindex.index_light_yellow'),
              (33, 'heatindex.index_yellow'),
              (41, 'heatindex.index_orange'),
              (54, 'heatindex.index_red'),
            ])
          else
            ...limits,
        ]);
      });
}

ToolEntry createEntry() => const ToolEntry(HeatIndexTool());
