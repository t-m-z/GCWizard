/// Zebra, Codetafel der DDR: das Tool.
library;

import '../../../domain/ddr_codes/ddr_code.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ZebraTool extends CodecTool<ZebraModel> {
  const ZebraTool();

  @override
  ToolDefinition get definition => zebraDefinition;

  @override
  ZebraModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(ZebraModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(ZebraModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(ZebraModel model, {required bool decrypt}) {
    final convert = decrypt ? ddrDecrypt : ddrEncrypt;
    return Ok(TextOutput(convert(model.input, _code, model.key)));
  }

  static const _code = DdrCode(
    letters: {
      ' ': '86',
      'A': '0',
      'E': '1',
      'I': '2',
      'N': '3',
      'AU': '41',
      'B': '42',
      'BE': '43',
      'C': '44',
      'CH': '45',
      'D': '46',
      'DE': '47',
      'DER': '48',
      'ER': '49',
      'F': '50',
      'G': '51',
      'GE': '52',
      'H': '53',
      'J': '54',
      'K': '55',
      'L': '56',
      'M': '57',
      'O': '58',
      'P': '60',
      'Q': '61',
      'R': '62',
      'RE': '63',
      'S': '64',
      'SCH': '65',
      'SE': '66',
      'ST': '67',
      'SU': '68',
      'T': '69',
      'TE': '70',
      'U': '71',
      'UNG': '73',
      'V': '74',
      'W': '75',
      'X': '76',
      'Y': '77',
      'Z': '78',
      '.': '80',
      ':': '81',
      ',': '82',
      '-': '83',
      '/': '84',
      '(': '85',
      ')': '87',
      '"': '88',
      'Ä': '40',
      'Ö': '59',
      'Ü': '72',
      'ZE': '79',
    },
    toDigits: '89',
    toLetters: '89',
    digitWidth: 3,
    fill: '86',
    fillWhole: false,
  );
}

ToolEntry createEntry() => const ToolEntry(ZebraTool());
