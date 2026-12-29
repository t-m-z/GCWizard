/// Eine Telefontaste je Buchstabe: das Tool.
library;

import '../../../domain/phone_keys/phone_keys.dart';
import '../../../domain/phone_keys/phone_models.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class VanitySingletapTool extends CalcTool<VanitySingletapModel> {
  const VanitySingletapTool();

  @override
  ToolDefinition get definition => vanitySingletapDefinition;

  @override
  VanitySingletapModel create(FieldValues values) =>
      (input: values.text('input'), space: values.choice('space'));

  @override
  Result<ToolOutput> run(VanitySingletapModel model, RunContext ctx) => Ok(
    TextOutput(
      singlePhoneKeys(model.input, phoneModels['simple_space_${model.space}']!),
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(VanitySingletapTool());
