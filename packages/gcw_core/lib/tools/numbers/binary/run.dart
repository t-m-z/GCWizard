/// Binärzahlen: das Tool.
library;

import '../../../domain/numeral_bases/numeral_bases.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BinaryTool extends CodecTool<BinaryModel> {
  const BinaryTool();

  @override
  ToolDefinition get definition => binaryDefinition;

  @override
  BinaryModel create(FieldValues values) => (
    input: values.text('input'),
    length: values.mode == 'encode' ? values.integer('length') : 0,
  );

  @override
  Result<ToolOutput> encode(BinaryModel model, RunContext ctx) =>
      _convert(model, 10, 2);

  @override
  Result<ToolOutput> decode(BinaryModel model, RunContext ctx) =>
      _convert(model, 2, 10);

  static Result<ToolOutput> _convert(BinaryModel model, int from, int to) =>
      numbersInBase(model.input, from, 'input').map(
        (numbers) => TextOutput(
          [
            for (final number in numbers)
              _pad(convertBase(number, from, to), model.length),
          ].join(' '),
        ),
      );

  /// Nullen hinter das Vorzeichen, bis die Zahl [length] Zeichen hat.
  static String _pad(String number, int length) => number.startsWith('-')
      ? '-${number.substring(1).padLeft(length, '0')}'
      : number.padLeft(length, '0');
}

ToolEntry createEntry() => const ToolEntry(BinaryTool());
