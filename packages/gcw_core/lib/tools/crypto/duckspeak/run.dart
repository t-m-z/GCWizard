/// Entensprache: jedes halbe Byte ein Nak-Laut: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DuckSpeakTool extends CodecTool<DuckSpeakModel> {
  const DuckSpeakTool();

  @override
  ToolDefinition get definition => duckSpeakDefinition;

  @override
  DuckSpeakModel create(FieldValues values) => (
    input: values.text('input'),
    digits: values.choice('version') == 'digits',
  );

  @override
  Result<ToolOutput> encode(DuckSpeakModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(DuckSpeakModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    DuckSpeakModel model, {
    required bool decrypt,
  }) {
    if (!decrypt) {
      if (model.digits) {
        return Ok(
          TextOutput(
            [
              for (final match in RegExp('[0-9]').allMatches(model.input))
                _naks[int.parse(match[0]!)],
            ].join(' '),
          ),
        );
      }
      final naks = <String>[];
      for (final rune in model.input.runes) {
        if (rune > 0xFF) {
          return Err(
            AppException(
              'error_duckspeak_char',
              fields: {'field': 'input', 'char': String.fromCharCode(rune)},
            ),
          );
        }
        naks.addAll([_naks[rune >> 4], _naks[rune & 0xF]]);
      }
      return Ok(TextOutput(naks.join(' ')));
    }
    final values = [
      for (final nak in model.input.trim().split(RegExp(r'\s+')))
        _naks.indexOf(nak),
    ];
    if (model.digits) {
      return Ok(TextOutput(values.where((value) => value >= 0).join()));
    }
    final text = StringBuffer();
    for (var i = 0; i + 1 < values.length; i += 2) {
      // Ein unbekannter Laut zählt mit, sonst verrutscht alles danach.
      if (values[i] < 0 || values[i + 1] < 0) {
        text.write('□');
      } else {
        text.writeCharCode(values[i] * 16 + values[i + 1]);
      }
    }
    // Unsichtbare Steuerzeichen fallen weg, Zeilenumbrüche nicht.
    return Ok(
      TextOutput(
        '$text'.replaceAll(
          RegExp(r'[\u0000-\u0008\u000B\u000C\u000E\u000F]'),
          '',
        ),
      ),
    );
  }

  static const _naks = [
    'Nak',
    'Nanak',
    'Nananak',
    'Nanananak',
    'Nak?',
    'nak?',
    'Naknak',
    'Naknaknak',
    'Nak.',
    'Naknak.',
    'Naknaknaknak',
    'nanak',
    'naknak',
    'nak!',
    'nak.',
    'naknaknak',
  ];
}

ToolEntry createEntry() => const ToolEntry(DuckSpeakTool());
