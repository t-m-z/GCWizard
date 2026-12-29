/// Wigwag: Signale mit einer Flagge: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/codes.dart';
import 'model.dart';

final class WigwagTool extends CodecTool<WigwagModel> {
  const WigwagTool();

  @override
  ToolDefinition get definition => wigwagDefinition;

  @override
  WigwagModel create(FieldValues values) =>
      (input: values.text('input'), code: wigwagCodes[values.choice('code')]!);

  @override
  Result<ToolOutput> encode(WigwagModel model, RunContext ctx) {
    final (:signs, :commands) = model.code;
    final names = commands.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final pattern = RegExp(
      '(?<![A-Z])(?:${names.join('|')})(?![A-Z])|[A-Z0-9]',
    );
    return Ok(
      TextOutput(
        [
          for (final match in pattern.allMatches(model.input.toUpperCase()))
            ?commands[match[0]] ?? signs[match[0]],
        ].join(' '),
      ),
    );
  }

  @override
  Result<ToolOutput> decode(WigwagModel model, RunContext ctx) {
    final signs = _reversed(model.code.signs);
    final commands = _reversed(model.code.commands);
    final text = StringBuffer();
    final also = <List<String>>[];
    var afterCommand = false;
    for (final match in RegExp(r'\d+').allMatches(model.input)) {
      final code = match[0]!;
      final sign = signs[code];
      final command = commands[code];
      if (sign != null && command != null && !also.any((r) => r[0] == code)) {
        also.add([code, sign, command]);
      }
      final isCommand = sign == null && command != null;
      if (text.isNotEmpty && (isCommand || afterCommand)) text.write(' ');
      text.write(sign ?? command ?? '?');
      afterCommand = isCommand;
    }
    if (also.isEmpty) return Ok(TextOutput('$text'));
    return Ok(
      SectionsOutput([
        (labelKey: 'telegraph_wigwag.text', output: TextOutput('$text')),
        (
          labelKey: 'telegraph_wigwag.also',
          output: TableOutput(const [
            'telegraph_wigwag.code',
            'telegraph_wigwag.digit',
            'telegraph_wigwag.command',
          ], also),
        ),
      ]),
    );
  }

  static Map<String, String> _reversed(Map<String, String> map) => {
    for (final MapEntry(:key, :value) in map.entries) value: key,
  };
}

ToolEntry createEntry() => const ToolEntry(WigwagTool());
