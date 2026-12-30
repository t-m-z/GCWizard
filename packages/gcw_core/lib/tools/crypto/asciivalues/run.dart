/// ASCII und Unicode: Zeichen als Zahlen: das Tool.
library;

import '../../../domain/text/character_codes.dart';
import '../../../domain/crosstotals/output.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AsciiValuesTool extends CodecTool<AsciiValuesModel> {
  const AsciiValuesTool();

  @override
  ToolDefinition get definition => asciiValuesDefinition;

  @override
  AsciiValuesModel create(FieldValues values) => (
    input: values.text('input'),
    base: int.parse(values.choice('base')),
    digits: values.integer('digits'),
  );

  @override
  Result<ToolOutput> encode(AsciiValuesModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(AsciiValuesModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    AsciiValuesModel model, {
    required bool decrypt,
  }) {
    final String text;
    final List<int> values;
    final ToolOutput output;
    if (decrypt) {
      values = characterCodes(
        model.input,
        base: model.base,
        digits: model.digits,
      );
      text = textOfCharacterCodes(values);
      output = TextOutput(text);
    } else {
      text = model.input;
      values = text.codeUnits;
      output = TextOutput(
        [
          for (final value in values)
            value
                .toRadixString(model.base)
                .toUpperCase()
                .padLeft(model.digits, '0'),
        ].join(' '),
      );
    }
    if (values.isEmpty) return const Ok(TextOutput(''));
    return Ok(
      SectionsOutput([
        (labelKey: 'asciivalues.result', output: output),
        ...crosstotalSections([
          CrosstotalGroup(values, text: text),
        ], CrosstotalKind.letters),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(AsciiValuesTool());
