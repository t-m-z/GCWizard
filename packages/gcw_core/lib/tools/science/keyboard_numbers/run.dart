/// Ziffern und Sonderzeichen auf denselben Tasten: das Tool.
library;

import '../../../domain/keyboards/number_rows.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class KeyboardNumbersTool extends CodecTool<KeyboardNumbersModel> {
  const KeyboardNumbersTool();

  @override
  ToolDefinition get definition => keyboardNumbersDefinition;

  @override
  KeyboardNumbersModel create(FieldValues values) =>
      (input: values.text('input'));

  @override
  Result<ToolOutput> encode(KeyboardNumbersModel model, RunContext ctx) =>
      _run(model, digitsToSymbols);

  @override
  Result<ToolOutput> decode(KeyboardNumbersModel model, RunContext ctx) =>
      _run(model, symbolsToDigits);

  static Result<ToolOutput> _run(
    KeyboardNumbersModel model,
    String Function(String text, NumberRow row) convert,
  ) => Ok(
    TableOutput(
      const ['keyboard_numbers.keyboard', 'keyboard_numbers.text'],
      [
        for (final row in numberRows) [row.nameKey, convert(model.input, row)],
      ],
      translatedColumns: const {0},
      sortTranslated: false,
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(KeyboardNumbersTool());
