/// Text umkehren: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';
import '../../../domain/text/reverse.dart';

final class ReverseTool extends CalcTool<ReverseModel> {
  const ReverseTool();

  @override
  ToolDefinition get definition => reverseDefinition;

  @override
  ReverseModel create(FieldValues values) =>
      (input: values.text('input'), order: values.choice('order'));

  @override
  Result<ToolOutput> run(ReverseModel model, RunContext ctx) => Ok(
    TextOutput(switch (model.order) {
      'blocks' => reverseBlocks(model.input),
      'in_blocks' => reverseInBlocks(model.input),
      _ => reverseText(model.input),
    }),
  );
}

ToolEntry createEntry() => const ToolEntry(ReverseTool());
