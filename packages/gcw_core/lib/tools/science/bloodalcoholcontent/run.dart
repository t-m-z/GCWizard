/// Blutalkohol: das Tool.
library;

import '../../../domain/alcohol/alcohol.dart';
import '../../../domain/measures/measures.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BloodAlcoholContentTool extends CalcTool<BloodAlcoholContentModel> {
  const BloodAlcoholContentTool();

  @override
  ToolDefinition get definition => bloodAlcoholContentDefinition;

  @override
  BloodAlcoholContentModel create(FieldValues values) => (
    volume: values.decimal('volume'),
    volumeUnit: values.unit('volume_unit'),
    abv: values.decimal('abv'),
    drinker: Drinker.values.byName(values.choice('person')),
    weight: values.decimal('weight'),
    weightUnit: values.unit('weight_unit'),
    height: values.decimal('height'),
    heightUnit: values.unit('height_unit'),
    age: values.integer('age'),
  );

  @override
  Result<ToolOutput> run(BloodAlcoholContentModel model, RunContext ctx) {
    final error =
        _positive('volume', model.volume) ??
        _percent(model.abv) ??
        _positive('weight', model.weight);
    if (error != null) return Err(error);
    double base(String category, double value, String unit) =>
        toBaseUnit(value, unitOf(ctx, category, unit));
    final results = bloodAlcohol(
      alcoholGrams(
        base('volume', model.volume, model.volumeUnit) * 1000000,
        model.abv,
      ),
      (
        drinker: model.drinker,
        weight: base('mass', model.weight, model.weightUnit) / 1000,
        height: base('length', model.height, model.heightUnit) * 100,
        age: model.age,
      ),
    );
    return Ok(
      TableOutput(
        const ['bloodalcoholcontent.method', 'bloodalcoholcontent.permille'],
        [
          for (final MapEntry(key: method, :value) in results.entries)
            [method, _text(value)],
        ],
      ),
    );
  }

  static String _text((double, double)? range) {
    if (range == null) return '-';
    final (low, high) = range;
    final text = low.toStringAsFixed(3);
    return low == high ? text : '$text – ${high.toStringAsFixed(3)}';
  }

  static AppException? _positive(String field, double value) =>
      value > 0 && value.isFinite
      ? null
      : AppException('error_alcohol_positive', fields: {'field': field});

  static AppException? _percent(double abv) => abv > 0 && abv <= 100
      ? null
      : const AppException('error_alcohol_abv', fields: {'field': 'abv'});
}

ToolEntry createEntry() => const ToolEntry(BloodAlcoholContentTool());
