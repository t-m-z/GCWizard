/// RSA mit kleinen Zahlen: das Tool.
library;

import '../../../domain/rsa/rsa.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RsaTool extends CodecTool<RsaModel> {
  const RsaTool();

  @override
  ToolDefinition get definition => rsaDefinition;

  @override
  RsaModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text(values.mode == 'decode' ? 'private_key' : 'public_key'),
    p: values.text('prime_p'),
    q: values.text('prime_q'),
  );

  @override
  Result<ToolOutput> encode(
    RsaModel model,
    RunContext ctx,
  ) => _run(model, 'public_key', (primes, key) {
    // Zahlen als Ganzes und jedes Zeichen mit seinem Wert.
    final numbers = RegExp(r'^[\d\s]*$').hasMatch(model.input)
        ? _numbers(model.input)
        : const <BigInt>[];
    final characters = [
      for (final unit in model.input.codeUnits) BigInt.from(unit),
    ];
    final tooLarge = {
      for (final value in [...numbers, ...characters])
        if (value >= primes.n) value,
    };
    TextOutput encrypted(List<BigInt> values) =>
        TextOutput(values.map((m) => m.modPow(key, primes.n)).join(' '));
    return [
      if (numbers.isNotEmpty)
        (labelKey: 'rsa_rsa.numbers_encrypted', output: encrypted(numbers)),
      (labelKey: 'rsa_rsa.characters_encrypted', output: encrypted(characters)),
      // Ab N kommt beim Entschlüsseln eine andere Zahl heraus.
      if (tooLarge.isNotEmpty)
        (labelKey: 'rsa_rsa.too_large', output: TextOutput(tooLarge.join(' '))),
    ];
  });

  @override
  Result<ToolOutput> decode(RsaModel model, RunContext ctx) =>
      _run(model, 'private_key', (primes, key) {
        final numbers = [
          for (final c in _numbers(model.input)) c.modPow(key, primes.n),
        ];
        final isText = numbers.every((m) => m <= BigInt.from(0x10FFFF));
        return [
          (
            labelKey: 'rsa_rsa.numbers_decrypted',
            output: TextOutput(numbers.join(' ')),
          ),
          if (isText)
            (
              labelKey: 'rsa_rsa.characters_decrypted',
              output: TextOutput(
                String.fromCharCodes(numbers.map((m) => m.toInt())),
              ),
            ),
        ];
      });

  static List<BigInt> _numbers(String text) => [
    for (final match in RegExp(r'\d+').allMatches(text))
      BigInt.parse(match[0]!),
  ];

  static Result<ToolOutput> _run(
    RsaModel model,
    String field,
    List<({String labelKey, ToolOutput output})> Function(
      RsaPrimes primes,
      BigInt key,
    )
    calculate,
  ) => rsaPrimes(model.p, model.q).flatMap(
    (primes) => rsaKey(model.key, field, primes).map(
      (keys) => SectionsOutput([
        if (model.input.isNotEmpty) ...calculate(primes, keys.key),
        (
          labelKey: 'rsa.parameters',
          output: TableOutput(
            const ['rsa.name', 'rsa.value'],
            [
              [
                field == 'public_key' ? 'rsa.private_key' : 'rsa.public_key',
                '${keys.other}',
              ],
              ['rsa.n', '${primes.n}'],
              ['rsa.phi', '${primes.phi}'],
            ],
            translatedColumns: const {0},
          ),
        ),
      ]),
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(RsaTool());
