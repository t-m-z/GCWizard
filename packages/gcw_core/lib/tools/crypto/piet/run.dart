/// Piet: das Tool.
library;

import '../../../domain/esoteric/program.dart';
import '../../../domain/images/image_file.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/piet.dart';
import 'logic/piet_image.dart';
import 'model.dart';

final class PietTool extends CodecTool<PietModel> {
  const PietTool();

  @override
  ToolDefinition get definition => pietDefinition;

  @override
  PietModel create(FieldValues values) {
    final read = values.mode == 'decode';
    return (
      text: read ? '' : values.text('text'),
      file: read ? values.file('file') : null,
      codel: read ? values.integer('codel') : 0,
      programInput: read ? values.text('program_input') : '',
      steps: read && values.flag('steps'),
    );
  }

  @override
  Result<ToolOutput> encode(PietModel model, RunContext ctx) {
    if (model.text.isEmpty) return const Ok(TextOutput(''));
    if (model.text.runes.contains(0)) return characterNotPossible(0);
    final (:width, :height, codel: _, :cells) = generatePiet(model.text);
    if (tooManyPixels(width, height) case final error?) return Err(error);
    final file = cellsPng(
      'piet.png',
      width,
      height,
      cells,
      pietColors,
      scale: cellScale(width, height),
    );
    return Ok(BinaryOutput(file.bytes, mime: file.mime!, name: file.name));
  }

  @override
  Future<Result<ToolOutput>> decode(PietModel model, RunContext ctx) async {
    final PietImage? read;
    switch (readImage(model.file!)) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        read = readPiet(imageSamples(value, channels: 3), model.codel);
    }
    final program = read;
    if (program == null) {
      return const Err(
        AppException('error_piet_size', fields: {'field': 'codel'}),
      );
    }
    await ctx.checkpoint();
    final trace = model.steps ? <PietStep>[] : null;
    return runProgram(
      ctx,
      (run) => interpretPiet(
        run,
        PietBlocks(program),
        model.programInput,
        trace: trace,
      ),
      more: () => [
        if (trace != null) ...[
          (
            labelKey: 'program.first_steps',
            output: TableOutput(
              const ['program.position', 'program.command', 'program.stack'],
              [
                for (final (:x, :y, :command, :stack) in trace)
                  ['$x,$y', command, stack],
              ],
            ),
          ),
          (
            labelKey: 'piet.size',
            output: TextOutput(
              '${program.width} × ${program.height} (${program.codel})',
            ),
          ),
        ],
      ],
    );
  }
}

ToolEntry createEntry() => const ToolEntry(PietTool());
