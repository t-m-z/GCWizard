/// Alle Teiler einer Zahl.
library;

import '../../../domain/crosstotals/output.dart';
import '../../../domain/primes/divisors.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DivisorTool extends CalcTool<DivisorModel> {
  const DivisorTool();

  @override
  ToolDefinition get definition => divisorDefinition;

  @override
  DivisorModel create(FieldValues values) =>
      (number: values.integer('number'), sums: values.flag('sums'));

  @override
  Future<Result<ToolOutput>> run(DivisorModel model, RunContext ctx) async {
    final divisors = await divisorsOf(model.number, ctx);
    final text = TextOutput(divisors.join(' '));
    if (!model.sums) return Ok(text);
    return Ok(
      SectionsOutput([
        (labelKey: 'divisor.divisors', output: text),
        ...crosstotalSections([
          CrosstotalGroup(divisors),
        ], CrosstotalKind.numbers),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(DivisorTool());
