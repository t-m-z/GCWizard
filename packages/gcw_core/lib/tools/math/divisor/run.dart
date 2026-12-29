/// Alle Teiler einer Zahl.
library;

import '../../../domain/crosstotals/output.dart';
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
    final divisors = await _divisors(model.number, ctx);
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

  /// Teiler aufsteigend: Zu jedem Teiler bis zur Wurzel gehört ein zweiter
  /// darüber.
  Future<List<int>> _divisors(int number, RunContext ctx) async {
    final small = <int>[];
    final large = <int>[];
    for (var i = 1; i * i <= number; i++) {
      if (i % 0x10000 == 0) await ctx.checkpoint();
      if (number % i != 0) continue;
      small.add(i);
      if (i * i != number) large.add(number ~/ i);
    }
    return [...small, ...large.reversed];
  }
}

ToolEntry createEntry() => const ToolEntry(DivisorTool());
