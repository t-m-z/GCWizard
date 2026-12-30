/// Gade: Ziffern sortiert auf Buchstaben verteilt: das Tool.
library;

import 'dart:convert';

import '../../../domain/formulas/formula_group.dart';
import '../../../domain/formulas/formula_mask.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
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
    formula: values.text('formula'),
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
    final values = {
      for (final (i, digit) in sorted.take(26).indexed)
        String.fromCharCode(65 + i): int.parse(digit),
    };
    return Ok(
      SectionsOutput([
        if (model.formula.trim().isNotEmpty)
          (
            labelKey: 'gade.formula',
            output: TextOutput(
              FormulaMask(model.formula, values.keys).fill(values),
            ),
          ),
        (
          labelKey: 'result',
          output: TableOutput(
            const ['gade.letter', 'gade.digit'],
            [
              for (final MapEntry(:key, :value) in values.entries)
                [key, '$value'],
            ],
          ),
        ),
        (labelKey: 'gade.parsed', output: TextOutput(parsed.join(' '))),
        (labelKey: 'gade.sorted', output: TextOutput(sorted.join())),
      ]),
    );
  }

  /// Die Buchstaben als Werte einer neuen Gruppe im Formelrechner.
  @override
  List<OpenToolAction> openActions(GadeModel model, ToolOutput output) => [
    if (output case SectionsOutput(:final sections))
      for (final section in sections)
        if (section.output case TableOutput(:final rows))
          OpenToolAction('formulasolver', {
            'input': jsonEncode(
              writeFormulaGroup((
                name: 'Gade',
                formulas: [
                  if (model.formula.trim().isNotEmpty)
                    (name: '', text: model.formula, padMinutes: true),
                ],
                values: [
                  for (final [letter, digit] in rows)
                    (name: letter, text: digit, range: false),
                ],
              )),
            ),
          }),
  ];
}

ToolEntry createEntry() => const ToolEntry(GadeTool());
