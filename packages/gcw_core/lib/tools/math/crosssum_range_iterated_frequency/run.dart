/// Häufigkeiten der iterierten Quersummen eines Bereichs: das Tool.
library;

import '../../../domain/crosstotals/range.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CrossSumRangeIteratedFrequencyTool
    extends CalcTool<CrossSumRangeIteratedFrequencyModel> {
  const CrossSumRangeIteratedFrequencyTool();

  @override
  ToolDefinition get definition => crossSumRangeIteratedFrequencyDefinition;

  @override
  CrossSumRangeIteratedFrequencyModel create(FieldValues values) => (
    range: crossSumRangeModel(values),
    byFrequency: values.choice('sort') == 'frequency',
  );

  @override
  Future<Result<ToolOutput>> run(
    CrossSumRangeIteratedFrequencyModel model,
    RunContext ctx,
  ) => crossSumFrequencies(
    model.range,
    digitalRoot,
    ctx,
    byFrequency: model.byFrequency,
  );
}

ToolEntry createEntry() =>
    const ToolEntry(CrossSumRangeIteratedFrequencyTool());
