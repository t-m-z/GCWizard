/// Robot Karol: das Tool.
library;

import '../../../domain/esoteric/karol_picture.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import '../../../domain/esoteric/karol.dart';
import 'model.dart';

final class KarolRobotTool extends CodecTool<KarolRobotModel> {
  const KarolRobotTool();

  @override
  ToolDefinition get definition => karolRobotDefinition;

  @override
  KarolRobotModel create(FieldValues values) => (
    input: values.text('input'),
    language: values.mode == 'encode' ? values.choice('language') : 'de',
  );

  @override
  Result<ToolOutput> encode(KarolRobotModel model, RunContext ctx) {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    return writeKarol(model.input, model.language).map((program) {
      final picture = karolPicture(runKarol(program).cells);
      return SectionsOutput([
        if (picture case Ok(:final value))
          (labelKey: 'karol_robot.picture', output: value),
        (labelKey: 'karol_robot.program', output: TextOutput(program)),
      ]);
    });
  }

  @override
  Result<ToolOutput> decode(KarolRobotModel model, RunContext ctx) {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    final (:cells, :unknown) = runKarol(model.input);
    return karolPicture(cells).map(
      (picture) => SectionsOutput([
        (labelKey: 'karol_robot.picture', output: picture),
        if (unknown.isNotEmpty)
          (
            labelKey: 'karol_robot.unknown',
            output: TextOutput(unknown.join(' ')),
          ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(KarolRobotTool());
