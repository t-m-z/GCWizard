/// COW, die Programmiersprache für Kühe: das Tool.
library;

import '../../../domain/esoteric/program.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../../../domain/esoteric/cow.dart';
import 'definition.dart';
import 'model.dart';

final class CowTool extends CodecTool<CowModel> {
  const CowTool();

  @override
  ToolDefinition get definition => cowDefinition;

  @override
  CowModel create(FieldValues values) => (
    input: values.text('input'),
    programInput: values.mode == 'decode' ? values.text('program_input') : '',
  );

  @override
  Result<ToolOutput> encode(CowModel model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final wrong = model.input.contains('\u0000')
        ? 0
        : characterAbove(model.input, 127);
    if (wrong != null) return characterNotPossible(wrong);
    return Ok(TextOutput(generateCow(model.input)));
  }

  @override
  Future<Result<ToolOutput>> decode(CowModel model, RunContext ctx) =>
      runProgram(
        ctx,
        (run) => interpretCow(run, model.input, model.programInput),
        stepLimit: 20000000,
      );
}

ToolEntry createEntry() => const ToolEntry(CowTool());
