/// Look-and-say mit beliebigem Text: das Tool.
library;

import '../../../domain/number_sequences/look_and_say.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// So viele Zeichen darf das Ergebnis haben.
const _maxLength = 1000000;

const _tooLong = AppException(
  'error_look_and_say_length',
  fields: {'field': 'input'},
);

final class LookAndSayTextTool extends CodecTool<LookAndSayTextModel> {
  const LookAndSayTextTool();

  @override
  ToolDefinition get definition => lookAndSayTextDefinition;

  @override
  LookAndSayTextModel create(FieldValues values) => (
    input: values.text('input'),
    count: values.mode == 'encode' ? values.integer('count') : 0,
    ignoreSpaces: values.flag('ignore_spaces'),
  );

  @override
  Future<Result<ToolOutput>> encode(
    LookAndSayTextModel model,
    RunContext ctx,
  ) async {
    var text = _input(model);
    final lines = <String>[];
    var length = 0;
    for (var i = 0; i < model.count; i++) {
      await ctx.checkpoint();
      text = lookAndSay(text);
      length += text.length;
      if (length > _maxLength) return const Err(_tooLong);
      lines.add(text);
    }
    return Ok(TextOutput(lines.join('\n')));
  }

  @override
  Future<Result<ToolOutput>> decode(
    LookAndSayTextModel model,
    RunContext ctx,
  ) async {
    var text = _input(model);
    final lines = <String>[];
    var length = 0;
    while (true) {
      await ctx.checkpoint();
      final before = lookAndSayReverse(text);
      if (before == null) break;
      length += before.length;
      if (length > _maxLength) return const Err(_tooLong);
      lines.add(before);
      if (before == text) break; // „22“ beschreibt sich selbst
      text = before;
    }
    return lines.isEmpty
        ? const Err(
            AppException('error_look_and_say', fields: {'field': 'input'}),
          )
        : Ok(TextOutput(lines.join('\n')));
  }

  static String _input(LookAndSayTextModel model) => model.ignoreSpaces
      ? model.input.replaceAll(RegExp(r'\s'), '')
      : model.input.trim();
}

ToolEntry createEntry() => const ToolEntry(LookAndSayTextTool());
