/// Humidex: das Tool.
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

final class HumidexTool extends CalcTool<HumidexModel> {
  const HumidexTool();

  @override
  ToolDefinition get definition => humidexDefinition;

  @override
  HumidexModel create(FieldValues values) => (
    temperature: values.decimal('temperature'),
    unit: values.unit('temperature_unit'),
    humidity: values.decimal('humidity'),
    outputUnit: values.unit('output_unit'),
  );

  @override
  Result<ToolOutput> run(HumidexModel model, RunContext ctx) =>
      air(ctx, model.temperature, model.unit, model.humidity).map((air) {
        final value = humidex(air);
        final unit = unitOf(ctx, 'temperature', model.outputUnit);
        final limits = [
          if (air.celsius < 21) 'humidex.low_temperature',
          if (air.humidity < 20) 'humidex.low_humidity',
        ];
        return weatherOutput(
          'humidex.result',
          measureOutput(value, unit),
          [
            if (limits.isEmpty)
              weatherHint(value, 'humidex.index_white', const [
                (16, 'humidex.index_green'),
                (30, 'humidex.index_yellow'),
                (40, 'humidex.index_orange'),
                (46, 'humidex.index_red'),
              ])
            else
              ...limits,
          ],
          more: [
            if (dewPoint(air) case final dewPoint?)
              (
                labelKey: 'humidex.dew_point',
                output: measureOutput(dewPoint, unit),
              ),
          ],
        );
      });
}

ToolEntry createEntry() => const ToolEntry(HumidexTool());
