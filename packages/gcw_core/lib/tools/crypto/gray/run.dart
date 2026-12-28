/// Gray-Code: das Tool. Es liefert die Zahlen dezimal und binär.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class GrayTool extends CodecTool<GrayModel> {
  const GrayTool();

  @override
  ToolDefinition get definition => grayDefinition;

  @override
  GrayModel create(FieldValues values) => GrayModel(
    values.text('input'),
    binary: values.choice('base') == grayBinary,
  );

  @override
  Result<ToolOutput> encode(GrayModel model, RunContext ctx) =>
      _output(encodeGray(model));

  @override
  Result<ToolOutput> decode(GrayModel model, RunContext ctx) =>
      _output(decodeGray(model));

  static Result<ToolOutput> _output(List<BigInt> numbers) {
    if (numbers.isEmpty) return const Ok(TextOutput(''));
    return Ok(
      SectionsOutput([
        (labelKey: 'gray.decimal', output: TextOutput(numbers.join(' '))),
        (
          labelKey: 'gray.binary',
          output: TextOutput(numbers.map((n) => n.toRadixString(2)).join(' ')),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(GrayTool());
