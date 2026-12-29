/// Primzahl-Alphabet: A ist die erste Primzahl, B die zweite: das Tool.
library;

import 'dart:math';

import '../../../domain/primes/primes.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PrimeAlphabetTool extends CodecTool<PrimeAlphabetModel> {
  const PrimeAlphabetTool();

  @override
  ToolDefinition get definition => primeAlphabetDefinition;

  @override
  PrimeAlphabetModel create(FieldValues values) => (
    input: values.text('input'),
    first: values.integer('first'),
    last: values.mode == 'encode' ? values.integer('last') : null,
    seed: values.mode == 'encode' ? values.integer('seed') : null,
  );

  @override
  Result<ToolOutput> encode(PrimeAlphabetModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(PrimeAlphabetModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    PrimeAlphabetModel model, {
    required bool decrypt,
  }) {
    if (decrypt) return _decode(model);
    final primes = primesUpTo(model.last!)
        .skipWhile((prime) => prime < model.first)
        .toList();
    final random = SeededRandom(model.seed!);
    final output = <int>[];
    for (final char in model.input.toUpperCase().split('')) {
      final index = latinLetters.indexOf(char);
      if (index < 0 || char.isEmpty) continue;
      // Nach Z beginnt das Alphabet wieder bei A.
      final numbers = [
        for (var i = index; i < primes.length; i += 26) primes[i],
      ];
      if (numbers.isEmpty) {
        return Err(
          AppException(
            'error_primealphabet_letter',
            fields: {'field': 'last', 'letter': char},
          ),
        );
      }
      output.add(numbers[random.nextInt(numbers.length)]);
    }
    return Ok(TextOutput(output.join(' ')));
  }

  static const _limit = 1000000;

  static Result<ToolOutput> _decode(PrimeAlphabetModel model) {
    final numbers = <int>[];
    for (final match in RegExp(r'\d+').allMatches(model.input)) {
      final digits = match[0]!.replaceFirst(RegExp('^0+'), '');
      final number = digits.length > 7 ? _limit + 1 : int.tryParse(digits) ?? 0;
      if (number > _limit) {
        return const Err(
          AppException(
            'error_primealphabet_limit',
            kind: ErrorKind.limit,
            limitKind: LimitKind.size,
            fields: {'field': 'input', 'max': _limit},
          ),
        );
      }
      numbers.add(number);
    }
    final letters = {
      for (final (i, prime) in primesUpTo(
        numbers.fold(0, max),
      ).skipWhile((prime) => prime < model.first).indexed)
        prime: latinLetters[i % 26],
    };
    return Ok(TextOutput([for (final n in numbers) letters[n] ?? '□'].join()));
  }
}

ToolEntry createEntry() => const ToolEntry(PrimeAlphabetTool());
