/// Bingo-Rufe: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/bingo_call_list.dart';
import 'model.dart';

final class BingoCallsTool extends CalcTool<BingoCallsModel> {
  const BingoCallsTool();

  @override
  ToolDefinition get definition => bingoCallsDefinition;

  @override
  BingoCallsModel create(FieldValues values) => ();

  @override
  Result<ToolOutput> run(BingoCallsModel model, RunContext ctx) => Ok(
    TableOutput(
      const [
        'bingo_calls.number',
        'bingo_calls.call',
        'bingo_calls.explanation',
      ],
      [
        for (final (i, (calls, explanation)) in bingoCallList.indexed)
          ['${i + 1}', calls.join('\n'), explanation],
      ],
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(BingoCallsTool());
