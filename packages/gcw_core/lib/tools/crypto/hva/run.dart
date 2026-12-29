/// HV A, Codetafeln der Auslandsspionage der DDR: das Tool.
library;

import '../../../domain/ddr_codes/ddr_code.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class HvaTool extends CodecTool<HvaModel> {
  const HvaTool();

  @override
  ToolDefinition get definition => hvaDefinition;

  @override
  HvaModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    table: values.choice('table'),
  );

  @override
  Result<ToolOutput> encode(HvaModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(HvaModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(HvaModel model, {required bool decrypt}) {
    final convert = decrypt ? ddrDecrypt : ddrEncrypt;
    return Ok(
      TextOutput(
        convert(
          model.input,
          model.table == '1950' ? _table1950 : _table1970,
          model.key,
        ),
      ),
    );
  }

  static const _table1950 = DdrCode(
    letters: {
      'I': '0',
      'R': '1',
      'N': '2',
      'E': '8',
      'S': '6',
      'T': '5',
      'A': '91',
      'B': '96',
      'C': '95',
      'D': '98',
      'F': '94',
      'G': '97',
      'H': '41',
      'J': '40',
      'K': '42',
      'L': '46',
      'M': '48',
      'O': '49',
      'P': '43',
      'Q': '72',
      'U': '75',
      'V': '74',
      'W': '77',
      'X': '31',
      'Y': '30',
      'Z': '32',
      'Ä': '90',
      'Ö': '47',
      'Ü': '78',
      'ß': '76',
      '.': '38',
      ',': '34',
      '-': '39',
      ':': '37',
      '(': '33',
      ')': '33',
    },
    words: {
      'BERICHT': '92',
      'INFORMATION': '99',
      'BESTÄTIGEN': '45',
      'STIMMUNG': '44',
      'BENÖTIGEN': '71',
      'ABLAGE': '70',
      'TELEGRAMM': '79',
      'POST ERHALTEN': '73',
      'TREFF': '36',
    },
    readOnly: {'93': 'No'},
    toDigits: '35',
    toLetters: '35',
    digitWidth: 3,
    fill: '38',
  );

  static const _table1970 = DdrCode(
    letters: {
      'S': '7',
      'E': '9',
      'A': '8',
      'I': '2',
      'T': '5',
      'N': '4',
      'B': '69',
      'C': '68',
      'D': '64',
      'F': '66',
      'G': '60',
      'H': '07',
      'J': '09',
      'K': '08',
      'L': '02',
      'M': '04',
      'O': '01',
      'P': '03',
      'Q': '00',
      'R': '17',
      'U': '12',
      'V': '11',
      'W': '16',
      'X': '10',
      'Y': '37',
      'Z': '39',
      'Ä': '67',
      'Ö': '06',
      'Ü': '15',
      'ß': '18',
      ':': '31',
      '.': '32',
      ',': '35',
      '(': '36',
      ')': '36',
      '/': '30',
      '-': '34',
    },
    words: {
      'ERHALTEN': '62',
      'BENÖTIGEN': '65',
      'MITTEILEN': '61',
      'MITTEILUNG': '61',
      'TELEGRAMM': '63',
      'INFORMATION': '05',
      'STIMMUNG': '19',
      'BERICHT': '14',
      'BESTÄTIGEN': '13',
      'TBK': '33',
    },
    readOnly: {'61': 'MITTEILEN/-UNG'},
    toDigits: '38',
    toLetters: '38',
    digitWidth: 3,
    fill: '32',
  );
}

ToolEntry createEntry() => const ToolEntry(HvaTool());
