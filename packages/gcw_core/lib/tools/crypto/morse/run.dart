/// Morsecode: das Tool.
library;

import '../../../domain/morse/morse.dart';
import '../../../src/fields.dart';
import '../../../src/key_pad.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class MorseTool extends CodecTool<MorseModel> implements HasKeyPad {
  const MorseTool();

  static const _dot = PadKey('.', nameKey: 'morse.key_dot', label: '•');
  static const _dash = PadKey('-', nameKey: 'morse.key_dash');
  static const _long = PadKey('–', nameKey: 'morse.key_long');
  static const _longest = PadKey('―', nameKey: 'morse.key_longest');
  static const _gap = PadKey('\u202F', nameKey: 'morse.key_gap');

  static const _signs = {
    'itu': [_dot, _dash],
    'patent1838': [_dot, _dash, _long, _gap],
    'vail1844': [_dot, _dash, _long, _longest, _gap],
    'gerke': [_dot, _dash, _longest],
    'steinheil': [
      PadKey('.', nameKey: 'morse.key_lower'),
      PadKey('·', nameKey: 'morse.key_upper'),
    ],
  };

  @override
  KeyPad? keyPad(String field, Map<String, Object?> values) =>
      field == 'input' && values['mode'] == 'decode'
      ? KeyPad([
          _signs[values['code']] ?? const [],
          const [
            PadKey(' ', nameKey: 'morse.key_letter'),
            PadKey(' | ', nameKey: 'morse.key_word', label: '|'),
          ],
        ])
      : null;

  @override
  ToolDefinition get definition => morseDefinition;

  @override
  MorseModel create(FieldValues values) => (
    input: values.text('input'),
    code: MorseCode.values.byName(values.choice('code')),
  );

  @override
  Result<ToolOutput> encode(MorseModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(MorseModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(MorseModel model, {required bool decrypt}) {
    if (!decrypt) {
      final morse = encodeMorse(model.input, model.code);
      // Nur für die Anzeige: Ein Zeilenumbruch darf kein Zeichen zerteilen.
      return Ok(
        TextOutput(
          morse,
          display: morse
              .replaceAll('\u2003', '  ')
              .replaceAllMapped(
                RegExp(r'[^\s|](?=[^\s|])'),
                (match) => '${match[0]}\u2060',
              ),
        ),
      );
    }
    final (:text, :ambiguous) = decodeMorse(model.input, model.code);
    if (ambiguous.isEmpty) return Ok(TextOutput(text));
    return Ok(
      SectionsOutput([
        (labelKey: 'morse.text', output: TextOutput(text)),
        (
          labelKey: 'morse.ambiguous',
          output: TextOutput(
            [
              for (final MapEntry(:key, :value) in ambiguous.entries)
                '${model.code == MorseCode.steinheil ? key.replaceAll('-', '·') : key}'
                    ' = ${value.join(' / ')}',
            ].join('\n'),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(MorseTool());
