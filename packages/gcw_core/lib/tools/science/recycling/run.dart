/// Recycling-Codes: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/recycling_codes.dart';
import 'model.dart';

final class RecyclingTool extends CalcTool<RecyclingModel> {
  const RecyclingTool();

  @override
  ToolDefinition get definition => recyclingDefinition;

  @override
  RecyclingModel create(FieldValues values) => ();

  @override
  Result<ToolOutput> run(RecyclingModel model, RunContext ctx) => Ok(
    TableOutput(
      const ['recycling.code', 'recycling.sign', 'recycling.material'],
      [
        for (final (code, sign, name) in recyclingCodes) [code, sign, name],
      ],
      translatedColumns: const {2},
      sortTranslated: false,
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(RecyclingTool());
