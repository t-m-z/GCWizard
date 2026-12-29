/// Alkoholmenge: das Tool.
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

final class AlcoholMassTool extends CalcTool<AlcoholMassModel> {
  const AlcoholMassTool();

  @override
  ToolDefinition get definition => alcoholMassDefinition;

  @override
  AlcoholMassModel create(FieldValues values) => (
    calculate: values.choice('calculate'),
    volume: values.decimal('volume'),
    volumeUnit: values.unit('volume_unit'),
    abv: values.decimal('abv'),
    mass: values.decimal('mass'),
    massUnit: values.unit('mass_unit'),
  );

  @override
  Result<ToolOutput> run(AlcoholMassModel model, RunContext ctx) {
    final volumeUnit = unitOf(ctx, 'volume', model.volumeUnit);
    final massUnit = unitOf(ctx, 'mass', model.massUnit);
    // Das gesuchte Feld zählt nicht, nur seine Einheit.
    final error = switch (model.calculate) {
      'mass' => _positive('volume', model.volume) ?? _percent(model.abv),
      'volume' => _percent(model.abv) ?? _positive('mass', model.mass),
      _ => _positive('volume', model.volume) ?? _positive('mass', model.mass),
    };
    if (error != null) return Err(error);
    final milliliters = toBaseUnit(model.volume, volumeUnit) * 1000000;
    final grams = toBaseUnit(model.mass, massUnit);
    if (model.calculate == 'mass') {
      return Ok(measureOutput(alcoholGrams(milliliters, model.abv), massUnit));
    }
    if (model.calculate == 'volume') {
      return Ok(
        measureOutput(
          alcoholMilliliters(grams, model.abv) / 1000000,
          volumeUnit,
        ),
      );
    }
    final abv = alcoholByVolume(grams, milliliters);
    return abv <= 100
        ? Ok(numberWithSymbol(abv, '%'))
        : const Err(
            AppException('error_alcoholmass_full', fields: {'field': 'mass'}),
          );
  }

  static AppException? _positive(String field, double value) =>
      value > 0 && value.isFinite
      ? null
      : AppException('error_alcohol_positive', fields: {'field': field});

  static AppException? _percent(double abv) => abv > 0 && abv <= 100
      ? null
      : const AppException('error_alcohol_abv', fields: {'field': 'abv'});
}

ToolEntry createEntry() => const ToolEntry(AlcoholMassTool());
