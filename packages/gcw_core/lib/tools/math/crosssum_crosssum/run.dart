/// Quersumme einer ganzen Zahl, auch iteriert und alternierend.
library;

import '../../../domain/crosstotals/output.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CrossSumTool extends CalcTool<CrossSumModel> {
  const CrossSumTool();

  @override
  ToolDefinition get definition => crossSumDefinition;

  @override
  CrossSumModel create(FieldValues values) =>
      (number: values.integer('number'));

  @override
  Result<ToolOutput> run(CrossSumModel model, RunContext ctx) {
    return Ok(
      SectionsOutput(
        crosstotalSections([
          CrosstotalGroup([model.number]),
        ], CrosstotalKind.number),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CrossSumTool());
