/// Echo-Chiffre: Spiegelung im Kreis: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class EchoTool extends CodecTool<EchoModel> {
  const EchoTool();

  @override
  ToolDefinition get definition => echoDefinition;

  @override
  EchoModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> encode(EchoModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(EchoModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(EchoModel model, {required bool decrypt}) {
    final (:input, :key) = model;
    if (input.length < 2) return _error('error_echo_short', 'input');
    if (key.length.isEven) return _error('error_echo_even', 'key');
    final output = StringBuffer(input[0]);
    var last = key.indexOf(input[0]);
    if (last < 0) return _error('error_echo_character', 'input');
    for (final char in input.split('').skip(1)) {
      final position = key.indexOf(char);
      if (position < 0) return _error('error_echo_character', 'input');
      // Verschlüsseln: p = 2 k - l. Entschlüsseln: k = (p + l) / 2; bei
      // ungerader Länge n teilt (n + 1) / 2 durch zwei.
      final next = decrypt
          ? (position + last) * ((key.length + 1) ~/ 2) % key.length
          : (2 * position - last) % key.length;
      output.write(key[next]);
      last = decrypt ? next : position;
    }
    return Ok(TextOutput('$output'));
  }

  static Err<ToolOutput> _error(String code, String field) =>
      Err(AppException(code, fields: {'field': field}));
}

ToolEntry createEntry() => const ToolEntry(EchoTool());
