/// Kaprekars Verfahren bis zur 6174: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class KaprekarTool extends CalcTool<KaprekarModel> {
  const KaprekarTool();

  @override
  ToolDefinition get definition => kaprekarDefinition;

  @override
  KaprekarModel create(FieldValues values) =>
      (number: values.integer('number'));

  @override
  Result<ToolOutput> run(KaprekarModel model, RunContext ctx) {
    var digits = _fourDigits(model.number);
    if (digits.split('').toSet().length == 1) {
      return const Err(
        AppException('error_kaprekar_same_digits', fields: {'field': 'number'}),
      );
    }
    final steps = <List<String>>[];
    while (digits != '6174') {
      final ascending = (digits.split('')..sort()).join();
      final descending = ascending.split('').reversed.join();
      digits = _fourDigits(int.parse(descending) - int.parse(ascending));
      steps.add([descending, ascending, digits]);
    }
    return Ok(
      SectionsOutput([
        (labelKey: 'kaprekar.steps', output: NumberOutput(steps.length)),
        if (steps.isNotEmpty) ...[
          (
            labelKey: 'kaprekar.numbers',
            output: TextOutput([for (final step in steps) step[2]].join(' ')),
          ),
          (
            labelKey: 'kaprekar.calculation',
            output: TableOutput(const [
              'kaprekar.descending',
              'kaprekar.ascending',
              'kaprekar.difference',
            ], steps),
          ),
        ],
      ]),
    );
  }

  static String _fourDigits(int number) => '$number'.padLeft(4, '0');
}

ToolEntry createEntry() => const ToolEntry(KaprekarTool());
