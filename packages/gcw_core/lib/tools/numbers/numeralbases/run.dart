/// Zahlensysteme: das Tool.
library;

import '../../../domain/numeral_bases/numeral_bases.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NumeralBasesTool extends CalcTool<NumeralBasesModel> {
  const NumeralBasesTool();

  @override
  ToolDefinition get definition => numeralBasesDefinition;

  @override
  NumeralBasesModel create(FieldValues values) => (
    input: values.text('input'),
    from: values.integer('from'),
    frequent: values.choice('output') == 'frequent',
    to: values.integer('to'),
  );

  @override
  Result<ToolOutput> run(NumeralBasesModel model, RunContext ctx) {
    if (model.from.abs() < 2) return _base('from');
    if (!model.frequent && model.to.abs() < 2) return _base('to');
    return numbersInBase(model.input, model.from, 'input').map((numbers) {
      String convert(int base) =>
          [for (final number in numbers) convertBase(number, model.from, base)]
              .join(' ');
      if (!model.frequent || numbers.isEmpty) {
        return TextOutput(convert(model.to));
      }
      return TableOutput(
        const ['numeralbases.base', 'numeralbases.number'],
        [
          for (final base in _frequent) ['$base', convert(base)],
        ],
      );
    });
  }

  static Result<ToolOutput> _base(String field) =>
      Err(AppException('error_numeralbases_base', fields: {'field': field}));

  static final _frequent = [for (var base = 2; base <= 20; base++) base, 60];
}

ToolEntry createEntry() => const ToolEntry(NumeralBasesTool());
