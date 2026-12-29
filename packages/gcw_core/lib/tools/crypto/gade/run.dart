/// Gade: Ziffern sortiert auf Buchstaben verteilt: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class GadeTool extends CalcTool<GadeModel> {
  const GadeTool();

  @override
  ToolDefinition get definition => gadeDefinition;

  @override
  GadeModel create(FieldValues values) => (
    input: values.text('input'),
    type: values.choice('type'),
    letterValues: values.flag('letter_values'),
  );

  @override
  Result<ToolOutput> run(GadeModel model, RunContext ctx) {
    final parsed = [
      for (final match in RegExp(
        '[A-Z]|[0-9]+',
      ).allMatches(model.input.toUpperCase()))
        if (!match[0]!.startsWith(RegExp('[A-Z]')))
          match[0]!
        else if (model.letterValues)
          '${match[0]!.codeUnitAt(0) - 64}',
    ];
    final digits = parsed.join().split('')..removeWhere((d) => d.isEmpty);
    // Edag und Ewol sind Gade und Lowe rückwärts.
    final descending = model.type == 'edag' || model.type == 'ewol';
    final byParity = model.type == 'lowe' || model.type == 'ewol';
    const all = '0123456789';
    final missing = all.split('').where((d) => !digits.contains(d)).toList();
    digits.sort();
    var sorted = [
      ...descending ? digits.reversed : digits,
      ...descending ? missing.reversed : missing,
    ];
    if (byParity) {
      bool isEven(String digit) => int.parse(digit).isEven;
      final even = sorted.where(isEven);
      final odd = sorted.where((digit) => !isEven(digit));
      sorted = descending ? [...odd, ...even] : [...even, ...odd];
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'result',
          output: TableOutput(
            const ['gade.letter', 'gade.digit'],
            [
              for (final (i, digit) in sorted.take(26).indexed)
                [String.fromCharCode(65 + i), digit],
            ],
          ),
        ),
        (labelKey: 'gade.parsed', output: TextOutput(parsed.join(' '))),
        (labelKey: 'gade.sorted', output: TextOutput(sorted.join())),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(GadeTool());
