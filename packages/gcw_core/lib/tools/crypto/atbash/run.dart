/// Atbasch: das Tool.
library;

import '../../../domain/ciphers/atbash.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AtbashTool extends CalcTool<AtbashModel> {
  const AtbashTool();

  @override
  ToolDefinition get definition => atbashDefinition;

  @override
  AtbashModel create(FieldValues values) => AtbashModel(
    values.text('input'),
    historic: values.choice('alphabet') == atbashHistoric,
  );

  @override
  Result<ToolOutput> run(AtbashModel model, RunContext ctx) =>
      Ok(TextOutput(atbash(model.input, historic: model.historic)));
}

ToolEntry createEntry() => const ToolEntry(AtbashTool());
