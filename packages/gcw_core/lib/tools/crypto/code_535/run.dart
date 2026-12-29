/// 535, Codetafel der Grenztruppen der DDR: das Tool.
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

final class Code535Tool extends CodecTool<Code535Model> {
  const Code535Tool();

  @override
  ToolDefinition get definition => code535Definition;

  @override
  Code535Model create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(Code535Model model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(Code535Model model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(Code535Model model, {required bool decrypt}) {
    if (!decrypt && RegExp('[0-9]').hasMatch(model.input)) {
      return const Err(
        AppException('error_code_535_digits', fields: {'field': 'input'}),
      );
    }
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
      'B': '60',
      'C': '61',
      'D': '62',
      'F': '63',
      'G': '64',
      'H': '65',
      'J': '66',
      'K': '67',
      'L': '68',
      'M': '69',
      'O': '70',
      'P': '71',
      'Q': '72',
      'T': '73',
      'U': '74',
      'V': '75',
      'W': '76',
      'X': '77',
      'Y': '78',
      'Z': '79',
      'Ä': '80',
      'Ö': '81',
      'Ü': '82',
      'ß': '83',
      ':': '85',
      '.': '87',
      ',': '88',
      '-': '89',
      '/': '86',
      '(': '84',
      ')': '84',
    },
    bookPrefix: '9',
    book: titanZCodes,
    bookWords: titanZWords,
    fill: '87',
  );
}

ToolEntry createEntry() => const ToolEntry(Code535Tool());
