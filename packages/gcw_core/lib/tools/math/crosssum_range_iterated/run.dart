/// Zahlen eines Bereichs mit einer bestimmten iterierten Quersumme: das Tool.
library;

import '../../../domain/crosstotals/range.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CrossSumRangeIteratedTool
    extends CalcTool<CrossSumRangeIteratedModel> {
  const CrossSumRangeIteratedTool();

  @override
  ToolDefinition get definition => crossSumRangeIteratedDefinition;

  @override
  CrossSumRangeIteratedModel create(FieldValues values) =>
      (range: crossSumRangeModel(values), expected: values.integer('expected'));

  @override
  Future<Result<ToolOutput>> run(
    CrossSumRangeIteratedModel model,
    RunContext ctx,
  ) => crossSumsInRange(model.range, model.expected, digitalRoot, ctx);
}

ToolEntry createEntry() => const ToolEntry(CrossSumRangeIteratedTool());
