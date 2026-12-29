/// Jupiter, Codetafel der DDR: das Tool.
library;

import '../../../domain/ddr_codes/ddr_code.dart';
import '../../../domain/ddr_codes/titan_z.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class JupiterTool extends CodecTool<JupiterModel> {
  const JupiterTool();

  @override
  ToolDefinition get definition => jupiterDefinition;

  @override
  JupiterModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(JupiterModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(JupiterModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(JupiterModel model, {required bool decrypt}) {
    final convert = decrypt ? ddrDecrypt : ddrEncrypt;
    return Ok(TextOutput(convert(model.input, _code, model.key)));
  }

  static const _code = DdrCode(
    letters: {
      'A': '0',
      'E': '1',
      'I': '2',
      'N': '3',
      'R': '4',
      'S': '5',
      'B': '71',
      'C': '72',
      'D': '73',
      'F': '74',
      'G': '75',
      'H': '76',
      'J': '77',
      'K': '78',
      'L': '79',
      'M': '80',
      'O': '81',
      'P': '83',
      'Q': '84',
      'T': '86',
      'U': '87',
      'V': '95',
      'W': '96',
      'X': '97',
      'Y': '98',
      'Z': '99',
      'Ä': '70',
      'Ö': '82',
      'Ü': '88',
      'ß': '85',
      '.': '90',
    },
    marks: {':': '93', '.': '90', '-': '92', '+': '91', '(': '94', ')': '94'},
    toDigits: '89',
    toLetters: '89',
    digitWidth: 3,
    bookPrefix: '6',
    book: titanZCodes,
    bookWords: titanZWords,
    fill: '90',
  );
}

ToolEntry createEntry() => const ToolEntry(JupiterTool());
