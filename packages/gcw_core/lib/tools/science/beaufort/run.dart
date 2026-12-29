/// Windstärke nach Beaufort: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../domain/weather/weather.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../../../src/units.dart';
import 'definition.dart';
import 'model.dart';

final class BeaufortTool extends CalcTool<BeaufortModel> {
  const BeaufortTool();

  @override
  ToolDefinition get definition => beaufortDefinition;

  @override
  BeaufortModel create(FieldValues values) => (
    toBeaufort: values.choice('direction') == 'to',
    value: values.decimal('value'),
    unit: values.unit('unit'),
  );

  @override
  Result<ToolOutput> run(BeaufortModel model, RunContext ctx) {
    final unit = unitOf(ctx, 'velocity', model.unit);
    if (model.toBeaufort) {
      final speed = toBaseUnit(model.value, unit);
      return speed >= 0 && speed.isFinite
          ? Ok(NumberOutput(beaufort(speed)))
          : _error('error_beaufort_speed');
    }
    final force = model.value;
    if (force != force.roundToDouble() || force < 0 || force > 17) {
      return _error('error_beaufort_force');
    }
    final (low, high) = beaufortSpeeds(force.round());
    String text(double speed) => _text(fromBaseUnit(speed, unit), unit);
    return Ok(
      TextOutput(
        high == null
            ? '≥ ${text(low)} ${unit.symbol}'
            : '${text(low)} – ${text(high)} ${unit.symbol}',
      ),
    );
  }

  static Result<ToolOutput> _error(String code) =>
      Err(AppException(code, fields: const {'field': 'value'}));

  /// m/s auf Zehntel, kleinere Einheiten wie km/h und Knoten ganz.
  static String _text(double value, UnitInfo unit) => unit.factor < 1
      ? '${value.round()}'
      : unit.factor == 1
      ? value.toStringAsFixed(1)
      : displayNumber(double.parse(value.toStringAsPrecision(3)));
}

ToolEntry createEntry() => const ToolEntry(BeaufortTool());
