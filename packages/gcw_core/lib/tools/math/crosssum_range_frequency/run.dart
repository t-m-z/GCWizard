/// Häufigkeiten der Quersummen eines Bereichs: das Tool.
library;

import '../../../domain/crosstotals/range.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CrossSumRangeFrequencyTool
    extends CalcTool<CrossSumRangeFrequencyModel> {
  const CrossSumRangeFrequencyTool();

  @override
  ToolDefinition get definition => crossSumRangeFrequencyDefinition;

  @override
  CrossSumRangeFrequencyModel create(FieldValues values) => (
    range: crossSumRangeModel(values),
    byFrequency: values.choice('sort') == 'frequency',
  );

  @override
  Future<Result<ToolOutput>> run(
    CrossSumRangeFrequencyModel model,
    RunContext ctx,
  ) => crossSumFrequencies(
    model.range,
    digitSum,
    ctx,
    byFrequency: model.byFrequency,
  );
}

ToolEntry createEntry() => const ToolEntry(CrossSumRangeFrequencyTool());
