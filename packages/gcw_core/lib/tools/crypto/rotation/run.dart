/// ROT-5, ROT-18 und ROT-47: das Tool, ein Lauf für alle Mitglieder.
library;

import '../../../domain/rotation/rotation.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _rotations = {'rot5': rot5, 'rot18': rot18, 'rot47': rot47};

final class RotationTool extends CalcTool<RotationModel> {
  const RotationTool();

  @override
  ToolDefinition get definition => rotationDefinition;

  @override
  RotationModel create(FieldValues values) =>
      RotationModel(member: values.member, input: values.text('input'));

  @override
  Result<ToolOutput> run(RotationModel model, RunContext ctx) =>
      Ok(TextOutput(_rotations[model.member]!(model.input)));
}

ToolEntry createEntry() => const ToolEntry(RotationTool());
