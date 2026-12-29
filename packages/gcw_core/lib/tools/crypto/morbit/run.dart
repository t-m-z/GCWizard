/// Morbit: je zwei Morsezeichen werden eine Ziffer: das Tool.
library;

import '../../../domain/morse/morse.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class MorbitTool extends CodecTool<MorbitModel> {
  const MorbitTool();

  @override
  ToolDefinition get definition => morbitDefinition;

  @override
  MorbitModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(MorbitModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(MorbitModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(MorbitModel model, {required bool decrypt}) {
    final digits = _digits(model.key);
    if (!decrypt) {
      var signals = morseSignals(model.input);
      if (signals.length.isOdd) signals += ' ';
      return Ok(
        TextOutput(
          insertEveryNthCharacter(
            [
              for (var i = 0; i < signals.length; i += 2)
                digits[_pairs.indexOf(signals.substring(i, i + 2))],
            ].join(),
            5,
            ' ',
          ),
        ),
      );
    }
    final input = model.input.replaceAll(RegExp('[^0-9]'), '');
    if (input.contains('0')) {
      return const Err(
        AppException('error_morbit_zero', fields: {'field': 'input'}),
      );
    }
    return Ok(
      TextOutput(
        readMorseSignals(
          [
            for (final digit in input.split(''))
              if (digit.isNotEmpty) _pairs[digits.indexOf(int.parse(digit))],
          ].join(),
        ),
      ),
    );
  }

  static const _pairs = ['..', '.-', '. ', '-.', '--', '- ', ' .', ' -', '  '];

  /// Ziffern 1 bis 9 in der alphabetischen Reihenfolge der ersten neun Zeichen
  /// des Schlüssels; was fehlt, wird der Reihe nach aufgefüllt.
  static List<int> _digits(String key) {
    final chars = key.toUpperCase().split('').take(9).toList();
    if (key.isEmpty) chars.clear();
    final order = [for (var i = 0; i < chars.length; i++) i]
      ..sort((a, b) {
        final compared = chars[a].compareTo(chars[b]);
        return compared != 0 ? compared : a - b;
      });
    return [
      for (var i = 0; i < chars.length; i++) order.indexOf(i) + 1,
      for (var i = chars.length; i < 9; i++) i + 1,
    ];
  }
}

ToolEntry createEntry() => const ToolEntry(MorbitTool());
