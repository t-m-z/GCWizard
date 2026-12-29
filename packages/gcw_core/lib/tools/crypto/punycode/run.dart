/// Punycode: Domains mit Umlauten und anderen Schriften: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class PunycodeTool extends CodecTool<PunycodeModel> {
  const PunycodeTool();

  @override
  ToolDefinition get definition => punycodeDefinition;

  @override
  PunycodeModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(PunycodeModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(PunycodeModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(PunycodeModel model, {required bool decrypt}) {
    final labels = <String>[];
    for (final label in model.input.split('.')) {
      if (!decrypt) {
        final ascii = label.runes.every((rune) => rune < 0x80);
        labels.add(ascii ? label : 'xn--${encodePunycode(label)}');
        continue;
      }
      final match = RegExp(
        r'^(\s*)xn--(.*?)(\s*)$',
        caseSensitive: false,
        dotAll: true,
      ).firstMatch(label);
      if (match == null) {
        labels.add(label);
        continue;
      }
      final text = decodePunycode(match[2]!);
      if (text == null) {
        return Err(
          AppException(
            'error_punycode_invalid',
            fields: {'field': 'input', 'label': label.trim()},
          ),
        );
      }
      labels.add('${match[1]}$text${match[3]}');
    }
    return Ok(TextOutput(labels.join('.')));
  }
}

ToolEntry createEntry() => const ToolEntry(PunycodeTool());
