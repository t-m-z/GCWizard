/// Porta-Chiffre: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';
import 'table.dart';

final class PortaTool extends CalcTool<PortaModel> {
  const PortaTool();

  @override
  ToolDefinition get definition => portaDefinition;

  @override
  PortaModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    classic: values.choice('alphabet') == '22',
    reverse: values.choice('table') == 'reverse',
  );

  @override
  Result<ToolOutput> run(PortaModel model, RunContext ctx) {
    final output = porta(
      model.input,
      model.key,
      classic: model.classic,
      reverse: model.reverse,
    );
    return output == null
        ? const Err(AppException('error_porta_key', fields: {'field': 'key'}))
        : Ok(TextOutput(output));
  }
}

ToolEntry createEntry() => const ToolEntry(PortaTool());
