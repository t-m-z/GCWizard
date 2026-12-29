/// Zinsen und Zinseszinsen: das Tool.
library;

import 'dart:math';

import '../../../domain/measures/measures.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CompoundInterestTool extends CalcTool<CompoundInterestModel> {
  const CompoundInterestTool();

  @override
  ToolDefinition get definition => compoundInterestDefinition;

  @override
  CompoundInterestModel create(FieldValues values) => (
    calculate: values.choice('calculate'),
    initial: values.decimal('initial'),
    finalSum: values.decimal('final'),
    rate: values.decimal('rate'),
    years: values.decimal('years'),
    periods: const {
      'yearly': 1,
      'quarterly': 4,
      'monthly': 12,
      'weekly': 52,
      'daily360': 360,
      'daily365': 365,
    }[values.choice('frequency')],
  );

  @override
  Result<ToolOutput> run(CompoundInterestModel model, RunContext ctx) {
    final value = model.periods == null
        ? _simple(model)
        : _compound(model, model.periods!);
    final digits = switch (model.calculate) {
      'final' || 'initial' => 3,
      _ => 8,
    };
    return definedValue(value).map(
      (value) => TextOutput(
        '$value',
        display:
            '${decimalText(value, digits)}'
            '${model.calculate == 'rate' ? ' %' : ''}',
      ),
    );
  }

  static double _simple(CompoundInterestModel model) {
    final rate = model.rate / 100;
    final growth = model.finalSum / model.initial - 1;
    return switch (model.calculate) {
      'final' => model.initial * (1 + model.years * rate),
      'initial' => model.finalSum / (1 + model.years * rate),
      'rate' => 100 * growth / model.years,
      _ => growth / rate,
    };
  }

  /// [periods] ist die Anzahl der Zinsperioden im Jahr.
  static double _compound(CompoundInterestModel model, int periods) {
    final factor = 1 + model.rate / 100 / periods;
    final growth = model.finalSum / model.initial;
    return switch (model.calculate) {
      'final' => model.initial * pow(factor, periods * model.years),
      'initial' => model.finalSum / pow(factor, periods * model.years),
      'rate' => 100 * periods * (pow(growth, 1 / (model.years * periods)) - 1),
      _ => log(growth) / (periods * log(factor)),
    };
  }
}

ToolEntry createEntry() => const ToolEntry(CompoundInterestTool());
