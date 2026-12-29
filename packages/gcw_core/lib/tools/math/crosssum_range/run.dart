/// Zahlen eines Bereichs mit einer bestimmten Quersumme: das Tool.
library;

import '../../../domain/crosstotals/range.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CrossSumRangeSearchTool extends CalcTool<CrossSumRangeSearchModel> {
  const CrossSumRangeSearchTool();

  @override
  ToolDefinition get definition => crossSumRangeSearchDefinition;

  @override
  CrossSumRangeSearchModel create(FieldValues values) =>
      (range: crossSumRangeModel(values), expected: values.integer('expected'));

  @override
  Future<Result<ToolOutput>> run(
    CrossSumRangeSearchModel model,
    RunContext ctx,
  ) => crossSumsInRange(model.range, model.expected, digitSum, ctx);
}

ToolEntry createEntry() => const ToolEntry(CrossSumRangeSearchTool());
