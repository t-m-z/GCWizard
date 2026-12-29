/// Konstanten: Wert, Symbol, Einheit und weitere Namen der gewählten Konstante.
library;

import '../../../constant_registry.g.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Leerzeichen, die nur die Ziffern gruppieren, und Auslassungspunkte.
final _grouping = RegExp(r'(?<=\d) (?=\d)| …$');

final class ConstantsTool extends CalcTool<ConstantsModel> {
  const ConstantsTool();

  @override
  ToolDefinition get definition => constantsDefinition;

  @override
  ConstantsModel create(FieldValues values) =>
      ConstantsModel(values.choice('constant'));

  @override
  Result<ToolOutput> run(ConstantsModel model, RunContext ctx) {
    final constant = constants.firstWhere((c) => c.key == model.key);
    return Ok(
      SectionsOutput([
        (labelKey: 'constants.value', output: _number(constant.value)),
        if (constant.symbol.isNotEmpty)
          (labelKey: 'constants.symbol', output: TextOutput(constant.symbol)),
        if (constant.unit.isNotEmpty)
          (labelKey: 'constants.unit', output: TextOutput(constant.unit)),
        if (constant.uncertainty.isNotEmpty)
          (
            labelKey: 'constants.uncertainty',
            output: _number(constant.uncertainty),
          ),
        if (constant.nameKeys.isNotEmpty)
          (
            labelKey: 'constants.names',
            output: TableOutput(
              const ['constants.name'],
              [
                for (final key in constant.nameKeys) [key],
              ],
              translatedColumns: const {0},
            ),
          ),
      ]),
    );
  }

  /// Kopiert ohne die Leerzeichen zwischen den Ziffern.
  static TextOutput _number(String text) =>
      TextOutput(text.replaceAll(_grouping, ''), display: text);
}

ToolEntry createEntry() => const ToolEntry(ConstantsTool());
