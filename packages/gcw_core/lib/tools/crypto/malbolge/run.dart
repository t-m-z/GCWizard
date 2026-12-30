/// Malbolge, die schwerste Programmiersprache: das Tool.
library;

import '../../../domain/esoteric/program.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import '../../../domain/esoteric/malbolge.dart';
import 'model.dart';

final class MalbolgeTool extends CodecTool<MalbolgeModel> {
  const MalbolgeTool();

  @override
  ToolDefinition get definition => malbolgeDefinition;

  @override
  MalbolgeModel create(FieldValues values) => (
    input: values.text('input'),
    programInput: values.mode == 'decode' ? values.text('program_input') : '',
    strict: values.mode == 'decode' && values.flag('strict'),
    steps: values.mode == 'decode' && values.flag('steps'),
  );

  @override
  Future<Result<ToolOutput>> encode(MalbolgeModel model, RunContext ctx) async {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    for (final rune in model.input.runes) {
      if (!malbolgePossible(rune)) return characterNotPossible(rune);
    }
    final code = await generateMalbolge(model.input, ctx.checkpoint);
    if (code == null) {
      return const Err(
        AppException('error_malbolge_text', fields: {'field': 'input'}),
      );
    }
    return Ok(
      SectionsOutput([
        (labelKey: 'program.code', output: TextOutput(code)),
        (
          labelKey: 'malbolge.commands',
          output: TextOutput(malbolgeCommands(code)),
        ),
      ]),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(MalbolgeModel model, RunContext ctx) async {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final trace = model.steps ? <MalbolgeStep>[] : null;
    return runProgram(
      ctx,
      (run) => interpretMalbolge(
        run,
        model.input,
        model.programInput,
        strict: model.strict,
        trace: trace,
      ),
      stepLimit: 20000000,
      more: () => [
        if (trace != null && trace.isNotEmpty)
          (
            labelKey: 'program.first_steps',
            output: TableOutput(
              const ['program.position', 'program.command', 'program.meaning'],
              [
                for (final (:position, :command, :meaning) in trace)
                  ['$position', command, meaning],
              ],
            ),
          ),
      ],
    );
  }
}

ToolEntry createEntry() => const ToolEntry(MalbolgeTool());
