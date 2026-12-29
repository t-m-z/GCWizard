/// Ook!, Brainf**k für Orang-Utans: das Tool.
library;

import '../../../domain/esoteric/brainfk.dart';
import '../../../domain/esoteric/brainfk_variants.dart';
import '../../../domain/esoteric/program.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class OokTool extends CodecTool<OokModel> {
  const OokTool();

  @override
  ToolDefinition get definition => ookDefinition;

  @override
  OokModel create(FieldValues values) => (
    input: values.text('input'),
    programInput: values.mode == 'decode' ? values.text('program_input') : '',
  );

  @override
  Result<ToolOutput> encode(OokModel model, RunContext ctx) {
    final wrong = characterAbove(model.input, 255);
    if (wrong != null) return characterNotPossible(wrong);
    return Ok(
      TextOutput(
        brainfkVariants['ook']!.fromBrainfk(generateBrainfk(model.input)),
      ),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(OokModel model, RunContext ctx) =>
      runProgram(
        ctx,
        (run) => interpretBrainfk(
          run,
          shortOok.toBrainfk(model.input),
          model.programInput,
        ),
        stepLimit: 50000000,
      );
}

ToolEntry createEntry() => const ToolEntry(OokTool());
