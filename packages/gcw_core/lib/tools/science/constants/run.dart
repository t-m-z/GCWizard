/// Konstanten: zeigt Symbol, Wert und Einheit der gewählten Konstante.
library;

import '../../../constant_registry.g.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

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
    final unit = constant.unit.isEmpty ? '' : ' ${constant.unit}';
    return Ok(TextOutput('${constant.symbol} = ${constant.value}$unit'));
  }
}

ToolEntry createEntry() => const ToolEntry(ConstantsTool());
