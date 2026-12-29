/// Toki Pona: Zahlen und Buchstaben als Wörter: das Tool.
library;

import '../../../domain/substitution/substitution.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Größere Zahlen werden zu lang: ale steht für jede 100 einmal.
const _maxNumber = 100000;

const _numbers = {
  'ale': 100,
  'mute': 20,
  'luka': 5,
  'tu': 2,
  'wan': 1,
  'ala': 0,
};
const _digits = {
  '0': 'ala',
  '1': 'wan',
  '2': 'tu',
  '3': 'tu wan',
  '4': 'tu tu',
  '5': 'luka',
  '6': 'luka wan',
  '7': 'luka tu',
  '8': 'luka tu wan',
  '9': 'luka tu tu',
};
const _letters = {
  'a': 'akesi',
  'e': 'esun',
  'i': 'ilo',
  'j': 'jan',
  'k': 'kala',
  'l': 'luka',
  'm': 'mani',
  'n': 'nena',
  'o': 'oko',
  'p': 'pipi',
  's': 'suno',
  't': 'tomo',
  'u': 'uta',
  'w': 'waso',
};

final class TokiPonaTool extends CodecTool<TokiPonaModel> {
  const TokiPonaTool();

  @override
  ToolDefinition get definition => tokiPonaDefinition;

  @override
  TokiPonaModel create(FieldValues values) => (
    input: values.text('input'),
    coding: values.mode == 'encode' ? values.choice('coding') : null,
  );

  @override
  Result<ToolOutput> encode(TokiPonaModel model, RunContext ctx) {
    if (model.coding == 'numbers') {
      final words = <String>[];
      for (final part in model.input.split(' ')) {
        if (!RegExp(r'^\d+$').hasMatch(part)) {
          words.add(part);
        } else if ((int.tryParse(part) ?? _maxNumber + 1) case final number
            when number <= _maxNumber) {
          words.add(_number(number));
        } else {
          return const Err(
            AppException('error_toki_pona_number', fields: {'field': 'input'}),
          );
        }
      }
      return Ok(TextOutput(words.join(' ')));
    }
    final words = model.coding == 'digits' ? _digits : _letters;
    return Ok(
      TextOutput(
        model.input
            .toLowerCase()
            .split('')
            .map((c) => words.containsKey(c) ? '${words[c]} ' : c)
            .join()
            .trim(),
      ),
    );
  }

  @override
  Result<ToolOutput> decode(TokiPonaModel model, RunContext ctx) => Ok(
    TextOutput(
      substitution(model.input.toLowerCase(), {
        for (final MapEntry(:key, :value) in _numbers.entries) key: '$value',
        // luka steht für 5 und für L; die Zahl geht vor.
        for (final MapEntry(:key, :value) in _letters.entries)
          if (!_numbers.containsKey(value)) value: key,
      }),
    ),
  );

  static String _number(int number) {
    if (number == 0) return 'ala';
    final words = <String>[];
    for (final MapEntry(:key, :value) in _numbers.entries) {
      while (value > 0 && number >= value) {
        words.add(key);
        number -= value;
      }
    }
    return words.join(' ');
  }
}

ToolEntry createEntry() => const ToolEntry(TokiPonaTool());
