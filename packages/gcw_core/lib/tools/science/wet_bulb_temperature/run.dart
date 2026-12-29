/// Feuchtkugeltemperatur: das Tool.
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

final class WetBulbTemperatureTool extends CalcTool<WetBulbTemperatureModel> {
  const WetBulbTemperatureTool();

  @override
  ToolDefinition get definition => wetBulbTemperatureDefinition;

  @override
  WetBulbTemperatureModel create(FieldValues values) => (
    temperature: values.decimal('temperature'),
    unit: values.unit('temperature_unit'),
    humidity: values.decimal('humidity'),
    outputUnit: values.unit('output_unit'),
  );

  @override
  Result<ToolOutput> run(WetBulbTemperatureModel model, RunContext ctx) =>
      air(ctx, model.temperature, model.unit, model.humidity).map((air) {
        final value = wetBulbTemperature(air);
        final unit = unitOf(ctx, 'temperature', model.outputUnit);
        return weatherOutput(
          'wet_bulb_temperature.result',
          measureOutput(value, unit),
          [
            weatherHint(value, 'wet_bulb_temperature.index_black', const [
              (23, 'wet_bulb_temperature.index_purple'),
              (25, 'wet_bulb_temperature.index_blue'),
              (27, 'wet_bulb_temperature.index_light_blue'),
              (29, 'wet_bulb_temperature.index_green'),
              (31, 'wet_bulb_temperature.index_orange'),
              (33, 'wet_bulb_temperature.index_red'),
              (35, 'wet_bulb_temperature.index_dark_red'),
            ]),
          ],
        );
      });
}

ToolEntry createEntry() => const ToolEntry(WetBulbTemperatureTool());
