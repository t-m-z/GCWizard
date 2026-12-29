/// Tapir, Codetafel der DDR: das Tool.
library;

import '../../../domain/ddr_codes/ddr_code.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class TapirTool extends CodecTool<TapirModel> {
  const TapirTool();

  @override
  ToolDefinition get definition => tapirDefinition;

  @override
  TapirModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(TapirModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(TapirModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(TapirModel model, {required bool decrypt}) {
    final convert = decrypt ? ddrDecrypt : ddrEncrypt;
    return Ok(TextOutput(convert(model.input, _code, model.key)));
  }

  static const _code = DdrCode(
    letters: {
      ' ': '83',
      '\n': '80',
      'A': '0',
      'E': '1',
      'I': '2',
      'N': '3',
      'R': '4',
      'B': '50',
      'BE': '51',
      'C': '52',
      'CH': '53',
      'D': '54',
      'DE': '55',
      'F': '56',
      'G': '57',
      'GE': '58',
      'H': '59',
      'J': '60',
      'K': '61',
      'L': '62',
      'M': '63',
      'O': '64',
      'P': '67',
      'Q': '68',
      'S': '69',
      'T': '70',
      'TE': '71',
      'U': '72',
      'UN': '73',
      'V': '74',
      'W': '76',
      'X': '77',
      'Y': '78',
      'Z': '79',
      'Ä': '66',
      'Ö': '88',
      'Ü': '99',
      'ß': '65',
    },
    marks: {
      ' ': '83',
      '\n': '80',
      '.': '89',
      ':': '90',
      ',': '91',
      '-': '92',
      '/': '93',
      '(': '94',
      ')': '95',
      '+': '96',
      '=': '97',
      '"': '98',
    },
    readOnly: {
      '75': 'UNV.',
      '84': '[CODE]',
      '85': 'DDR',
      '86': 'BRD',
      '87': 'WB',
    },
    toDigits: '82',
    toLetters: '81',
    digitWidth: 2,
    fill: '83',
    fillWhole: false,
  );
}

ToolEntry createEntry() => const ToolEntry(TapirTool());
