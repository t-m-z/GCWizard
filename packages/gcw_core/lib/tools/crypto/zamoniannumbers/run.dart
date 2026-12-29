/// Zamonische Zahlen: das Tool.
library;

import '../../../domain/whole_numbers/whole_numbers.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/symbols.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ZamonianNumbersTool extends CodecTool<ZamonianNumbersModel>
    implements HasSymbolText {
  const ZamonianNumbersTool();

  @override
  ToolDefinition get definition => zamonianNumbersDefinition;

  @override
  ZamonianNumbersModel create(FieldValues values) =>
      values.text(values.mode == 'encode' ? 'number' : 'octal');

  /// Zu einer Dezimalzahl stehen die Zeichen der Zahl im Achtersystem da.
  @override
  String? symbolText(Map<String, Object?> values) => switch (values['number']) {
    final String text => switch (_toOctal(text)) {
      Ok(:final value) => value,
      Err() => '',
    },
    _ => null,
  };

  @override
  Result<ToolOutput> encode(ZamonianNumbersModel model, RunContext ctx) =>
      _toOctal(model).map(TextOutput.new);

  @override
  Result<ToolOutput> decode(ZamonianNumbersModel model, RunContext ctx) =>
      _convert(
        model,
        'octal',
        (block) => RegExp('[89]').hasMatch(block)
            ? Err(
                AppException(
                  'error_zamoniannumbers_digit',
                  fields: {'field': 'octal', 'number': block},
                ),
              )
            : Ok('${BigInt.parse(block, radix: 8)}'),
      ).map(TextOutput.new);
}

Result<String> _toOctal(String text) => _convert(
  text,
  'number',
  (block) => Ok(BigInt.parse(block).toRadixString(8)),
);

/// Rechnet jede Zahl in [text] mit [convert] um; was dazwischen steht, entfällt.
Result<String> _convert(
  String text,
  String field,
  Result<String> Function(String block) convert,
) {
  final numbers = <String>[];
  for (final match in RegExp(r'\d+').allMatches(text)) {
    final block = match[0]!;
    switch (wholeNumber(block, field).flatMap((_) => convert(block))) {
      case Ok(:final value):
        numbers.add(value);
      case Err(:final error):
        return Err(error);
    }
  }
  return Ok(numbers.join(' '));
}

ToolEntry createEntry() => const ToolEntry(ZamonianNumbersTool());
