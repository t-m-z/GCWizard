/// Kennys Code: drei Zeichen je Buchstabe, gezählt zur Basis 3: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class KennyTool extends CodecTool<KennyModel> {
  const KennyTool();

  @override
  ToolDefinition get definition => kennyDefinition;

  @override
  KennyModel create(FieldValues values) => (
    input: values.text('input'),
    keys: [
      for (final id in ['key1', 'key2', 'key3']) values.text(id),
    ],
    caseSensitive: values.flag('case_sensitive'),
  );

  @override
  Result<ToolOutput> encode(KennyModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(KennyModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(KennyModel model, {required bool decrypt}) {
    final keys = [for (final key in model.keys) key.toUpperCase()];
    for (final (i, key) in keys.indexed) {
      if (key.isEmpty || keys.indexOf(key) != i) {
        return Err(
          AppException('error_kenny_key', fields: {'field': 'key${i + 1}'}),
        );
      }
    }
    return Ok(TextOutput(decrypt ? _decode(model) : _encode(model)));
  }

  static String _encode(KennyModel model) {
    final out = StringBuffer();
    for (final char in normalizeUmlauts(model.input).split('')) {
      final value = char.isEmpty
          ? -1
          : latinLetters.indexOf(char.toUpperCase());
      if (value < 0) {
        out.write(char);
        continue;
      }
      final triple = [
        value ~/ 9,
        value ~/ 3 % 3,
        value % 3,
      ].map((digit) => model.keys[digit]).join();
      if (!model.caseSensitive) {
        out.write(triple);
      } else if (isUpperCase(char)) {
        out
          ..write(triple[0].toUpperCase())
          ..write(triple.substring(1).toLowerCase());
      } else {
        out.write(triple.toLowerCase());
      }
    }
    return '$out';
  }

  static String _decode(KennyModel model) {
    final (:input, :keys, :caseSensitive) = model;
    final byLength = [0, 1, 2]..sort((a, b) => keys[b].length - keys[a].length);
    // Ein Schlüssel an der Stelle [at], ohne Rücksicht auf die Schreibung.
    int? keyAt(int at) => byLength
        .where(
          (i) =>
              at + keys[i].length <= input.length &&
              input.substring(at, at + keys[i].length).toLowerCase() ==
                  keys[i].toLowerCase(),
        )
        .firstOrNull;

    final out = StringBuffer();
    var i = 0;
    while (i < input.length) {
      var end = i;
      var value = 0;
      var count = 0;
      while (count < 3) {
        final key = keyAt(end);
        if (key == null) break;
        value = value * 3 + key;
        end += keys[key].length;
        count++;
      }
      if (count == 3 && value < 26) {
        final letter = latinLetters[value];
        out.write(
          caseSensitive && !isUpperCase(input[i])
              ? letter.toLowerCase()
              : letter,
        );
        i = end;
      } else {
        // Kein Buchstabe: unverändert lassen.
        final length = count == 3 ? end - i : 1;
        final rest = input.substring(i, i + length);
        out.write(caseSensitive || rest == 'ß' ? rest : rest.toUpperCase());
        i += length;
      }
    }
    return '$out';
  }
}

ToolEntry createEntry() => const ToolEntry(KennyTool());
