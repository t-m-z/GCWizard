/// Farbringe eines Widerstands: das Tool.
library;

import '../../../domain/resistor/resistor.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/painter_scene.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _prefixes = {
  'none': ('Ω', 0),
  'milli': ('mΩ', -3),
  'kilo': ('kΩ', 3),
  'mega': ('MΩ', 6),
  'giga': ('GΩ', 9),
};

final class ResistorColorcodecalculatorTool
    extends CalcTool<ResistorColorcodecalculatorModel> {
  const ResistorColorcodecalculatorTool();

  @override
  ToolDefinition get definition => resistorColorcodecalculatorDefinition;

  @override
  ResistorColorcodecalculatorModel create(FieldValues values) => (
    digits: [
      values.choice('first'),
      values.choice('second'),
      if (values.choice('third') != 'none') values.choice('third'),
    ],
    multiplier: values.choice('multiplier'),
    tolerance: _ring(values.choice('tolerance')),
    temperature: _ring(values.choice('temperature')),
    prefix: values.choice('prefix'),
  );

  static String? _ring(String choice) => choice == 'none' ? null : choice;

  @override
  Result<ToolOutput> run(
    ResistorColorcodecalculatorModel model,
    RunContext ctx,
  ) {
    final (symbol, prefix) = _prefixes[model.prefix]!;
    final digits = model.digits.fold(
      0,
      (value, color) => 10 * value + resistorDigits.indexOf(color),
    );
    final tolerance =
        resistorTolerances[model.tolerance] ?? resistorDefaultTolerance;
    final exponent = resistorMultipliers[model.multiplier]! - prefix;
    // Hundertstel Prozent sind ganze Zahlen: 0,01 % ist 1.
    String limit(int sign) => displayNumber(
      scaled(digits * (10000 + sign * (tolerance * 100).round()), exponent - 4),
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'resistor_colorcodecalculator.picture',
          output: SceneOutput(
            [_picture(model)],
            name: 'resistor',
            large: true,
            display: [
              ...model.digits,
              model.multiplier,
              ?model.tolerance,
              ?model.temperature,
            ].join(' '),
          ),
        ),
        (
          labelKey: 'resistor_colorcodecalculator.value',
          output: TextOutput(
            '${displayNumber(scaled(digits, exponent))} $symbol ± $tolerance %',
          ),
        ),
        (
          labelKey: 'resistor_colorcodecalculator.range',
          output: TextOutput('${limit(-1)} $symbol – ${limit(1)} $symbol'),
        ),
        if (resistorTemperatureCoefficients[model.temperature]
            case final coefficient?)
          (
            labelKey: 'resistor_colorcodecalculator.coefficient',
            output: TextOutput('$coefficient · 10⁻⁶/K'),
          ),
      ]),
    );
  }

  static PainterScene _picture(ResistorColorcodecalculatorModel model) {
    PainterPolygon box(
      double left,
      double top,
      double width,
      double height,
      int color,
    ) => PainterPolygon([
      (left, top),
      (left + width, top),
      (left + width, top + height),
      (left, top + height),
    ], color: color);
    final rings = [...model.digits, model.multiplier];
    return PainterScene(160, 40, [
      box(0, 18, 160, 4, 0xFF9E9E9E),
      box(18, 4, 124, 32, 0xFF795548),
      box(19, 5, 122, 30, 0xFFF0DFC0),
      for (final (i, color) in rings.indexed)
        box(28 + 16.0 * i, 5, 8, 30, resistorColors[color]!),
      if (model.tolerance case final color?)
        box(104, 5, 8, 30, resistorColors[color.replaceFirst('_old', '')]!),
      if (model.temperature case final color?)
        box(122, 5, 8, 30, resistorColors[color]!),
    ]);
  }
}

ToolEntry createEntry() => const ToolEntry(ResistorColorcodecalculatorTool());
