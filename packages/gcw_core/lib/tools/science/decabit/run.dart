/// Decabit: Impulse der Rundsteuertechnik: das Tool.
library;

import '../../../domain/substitution/substitution.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/key_pad.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Impulsraster der Zahlen 0 bis 126, als Text gelesen ASCII.
const _codes = [
  '--+-+++-+-',
  '+--+++--+-',
  '+--++-+-+-',
  '+--+-++-+-',
  '----+++-++',
  '++--+++---',
  '++--++--+-',
  '++--+-+-+-',
  '++---++-+-',
  '---++++-+-',
  '+-+-+++---',
  '+-+-+-+-+-',
  '+-+--++-+-',
  '+---++-++-',
  '+---++--++',
  '--+++-++--',
  '---++-+++-',
  '+---+-++-+',
  '+--++--+-+',
  '+--++-+--+',
  '+-+++--+--',
  '+--+++-+--',
  '++--+-++--',
  '-+-++-++--',
  '+--++--++-',
  '+-+++-+---',
  '++-+--++--',
  '+-+-+-++--',
  '+--+-+++--',
  '+--+--++-+',
  '+-++-++---',
  '+-++-+-+--',
  '+-+-++-+--',
  '+---++++--',
  '+-+--+-++-',
  '+++--++---',
  '+++--+-+--',
  '+++---++--',
  '++---+++--',
  '--+-++++--',
  '++--++-+--',
  '-+-+-+-++-',
  '++----+++-',
  '+----+-+++',
  '++---+-+-+',
  '++-+-+-+--',
  '++-+-+--+-',
  '+++----++-',
  '++--+--++-',
  '+--+-+-++-',
  '++++----+-',
  '++-++---+-',
  '+-+++---+-',
  '-++++---+-',
  '+-+-+---++',
  '+++-++----',
  '+++-+-+---',
  '+-+-+--++-',
  '-++-+--++-',
  '+++-+----+',
  '++++-+----',
  '-+++-++---',
  '-+-+-++-+-',
  '++---++--+',
  '++-+--+--+',
  '++-+++----',
  '++++--+---',
  '+--++++---',
  '-+-++++---',
  '++-+--+-+-',
  '-++---+++-',
  '+---+-+++-',
  '--+-+-+++-',
  '+----++++-',
  '--+--++++-',
  '+++---+-+-',
  '+-++---++-',
  '+--+--+++-',
  '--++--+++-',
  '+-+---+-++',
  '-+++--+-+-',
  '-+-++-+-+-',
  '-+++---++-',
  '-+-++--++-',
  '-+---++++-',
  '-++++--+--',
  '-++-++-+--',
  '--++++-+--',
  '--++-+++--',
  '--++-+-++-',
  '+-++++----',
  '--++++--+-',
  '--++-++-+-',
  '+--+-+--++',
  '+-++----++',
  '-+-+++--+-',
  '-++-+-+-+-',
  '-+--++-++-',
  '---+++-++-',
  '-+--+-+++-',
  '+---+++-+-',
  '-+--+++-+-',
  '+-+-++--+-',
  '+--++-++--',
  '++-++--+--',
  '+-++--++--',
  '+-+--+++--',
  '-++--+++--',
  '++---+-++-',
  '++-+---++-',
  '+++-+---+-',
  '+++-+--+--',
  '++-+-++---',
  '++-++-+---',
  '+-+---+++-',
  '+-++--+-+-',
  '-+-+--+++-',
  '-+++-+-+--',
  '+-++-+--+-',
  '-++-+++---',
  '+++--+--+-',
  '+++++-----',
  '-+++++----',
  '--+++++---',
  '---+++++--',
  '----+++++-',
  '++++++++++',
];

final class DecabitTool extends CodecTool<DecabitModel> implements HasKeyPad {
  const DecabitTool();

  @override
  KeyPad? keyPad(String field, Map<String, Object?> values) =>
      field == 'input' && values['mode'] == 'decode'
      ? KeyPad([
          [
            ...padKeys([values['plus'], values['minus']]),
            PadKey.space,
          ],
        ])
      : null;

  @override
  ToolDefinition get definition => decabitDefinition;

  @override
  DecabitModel create(FieldValues values) => (
    input: values.text('input'),
    numeric: values.flag('numeric'),
    plus: values.text('plus'),
    minus: values.text('minus'),
  );

  @override
  Result<ToolOutput> encode(DecabitModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(DecabitModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(DecabitModel model, {required bool decrypt}) {
    if (model.plus.isEmpty ||
        model.minus.isEmpty ||
        model.plus == model.minus) {
      return const Err(
        AppException('error_decabit_signs', fields: {'field': 'plus'}),
      );
    }
    if (!decrypt) {
      final codes = <int>[];
      if (model.numeric) {
        for (final match in RegExp('[0-9]+').allMatches(model.input)) {
          final number = int.tryParse(match[0]!) ?? _codes.length;
          if (number >= _codes.length) {
            return Err(
              AppException(
                'error_decabit_number',
                fields: {
                  'field': 'input',
                  'number': match[0]!,
                  'max': _codes.length - 1,
                },
              ),
            );
          }
          codes.add(number);
        }
      } else {
        // Zeichen ohne Code fallen weg.
        codes.addAll(
          normalizeUmlauts(model.input).codeUnits
              .where((unit) => unit < _codes.length),
        );
      }
      return Ok(
        TextOutput(
          [
            for (final code in codes)
              substitution(_codes[code], {'+': model.plus, '-': model.minus}),
          ].join(' '),
        ),
      );
    }
    final signs = substitution(model.input, {
      model.plus: '+',
      model.minus: '-',
    }).replaceAll(RegExp('[^+-]'), '');
    final codes = <int>[];
    // Was kein Code ist, wird übersprungen, bis wieder einer passt.
    for (var i = 0; i + 10 <= signs.length;) {
      final code = _codes.indexOf(signs.substring(i, i + 10));
      if (code >= 0) codes.add(code);
      i += code >= 0 ? 10 : 1;
    }
    return Ok(
      TextOutput(model.numeric ? codes.join(' ') : String.fromCharCodes(codes)),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(DecabitTool());
