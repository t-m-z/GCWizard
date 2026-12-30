/// Römische Zahlen mit und ohne Subtraktionsregel: das Tool.
library;

import '../../../domain/roman_numbers/roman_numbers.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RomanNumbersTool extends CodecTool<RomanNumbersModel> {
  const RomanNumbersTool();

  @override
  ToolDefinition get definition => romanNumbersDefinition;

  @override
  RomanNumbersModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(RomanNumbersModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(RomanNumbersModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    RomanNumbersModel model, {
    required bool decrypt,
  }) {
    final words = model.input.split(RegExp(r'\s+'));
    final result = {true: <String>[], false: <String>[]};
    for (final word in words) {
      if (word.isEmpty) continue;
      if (decrypt) {
        final numeral = word.toUpperCase().replaceAll(RegExp('[^MDCLXVI]'), '');
        if (numeral.isEmpty) continue;
        result.forEach(
          (subtract, list) =>
              list.add('${readRoman(numeral, subtract: subtract)}'),
        );
      } else {
        final number = RegExp(r'^[0-9]+$').hasMatch(word)
            ? int.tryParse(word)
            : null;
        if (number == null || number < 1 || number > _max) {
          return Err(
            AppException(
              'error_romannumbers_number',
              fields: {'field': 'input', 'number': word},
            ),
          );
        }
        result.forEach(
          (subtract, list) => list.add(writeRoman(number, subtract: subtract)),
        );
      }
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'romannumbers.subtraction',
          output: TextOutput(result[true]!.join(' ')),
        ),
        (
          labelKey: 'romannumbers.addition',
          output: TextOutput(result[false]!.join(' ')),
        ),
      ]),
    );
  }

  static const _max = 100000;
}

ToolEntry createEntry() => const ToolEntry(RomanNumbersTool());
