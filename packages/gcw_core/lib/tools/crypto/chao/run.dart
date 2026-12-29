/// Chaocipher: das Tool.
library;

import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'cipher.dart';
import 'definition.dart';
import 'model.dart';

final class ChaoTool extends CodecTool<ChaoModel> {
  const ChaoTool();

  @override
  ToolDefinition get definition => chaoDefinition;

  @override
  ChaoModel create(FieldValues values) => (
    input: values.text('input'),
    cipherAlphabet: _alphabet(values, 'cipher_alphabet'),
    plainAlphabet: _alphabet(values, 'plain_alphabet'),
  );

  @override
  Result<ToolOutput> encode(ChaoModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(ChaoModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(ChaoModel model, {required bool decrypt}) {
    for (final (field, alphabet) in [
      ('cipher_alphabet_custom', model.cipherAlphabet),
      ('plain_alphabet_custom', model.plainAlphabet),
    ]) {
      if (alphabet.length != 26 || alphabet.split('').toSet().length != 26) {
        return Err(
          AppException('error_chao_alphabet', fields: {'field': field}),
        );
      }
    }
    return Ok(
      TextOutput(
        chao(
          model.input,
          cipherAlphabet: model.cipherAlphabet,
          plainAlphabet: model.plainAlphabet,
          decrypt: decrypt,
        ),
      ),
    );
  }

  static String _alphabet(FieldValues values, String field) =>
      switch (values.choice(field)) {
        'az' => latinLetters,
        'za' => latinLetters.split('').reversed.join(),
        _ => values.text('${field}_custom').trim().toUpperCase(),
      };
}

ToolEntry createEntry() => const ToolEntry(ChaoTool());
