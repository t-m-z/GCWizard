/// Deadfish: vier Befehle, ein Wert: das Tool.
library;

import '../../../domain/esoteric/deadfish.dart';
import '../../../domain/esoteric/program.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DeadfishTool extends CodecTool<DeadfishModel> {
  const DeadfishTool();

  @override
  ToolDefinition get definition => deadfishDefinition;

  @override
  DeadfishModel create(FieldValues values) => (
    input: values.text('input'),
    commands: values.choice('variant') == 'xkcd' ? 'xdkc' : 'idso',
  );

  @override
  Result<ToolOutput> encode(DeadfishModel model, RunContext ctx) {
    final wrong = characterAbove(model.input, 255);
    if (wrong != null) return characterNotPossible(wrong);
    final [up, down, square, print] = model.commands.split('');
    final code = StringBuffer();
    var value = 0;
    for (final character in model.input.codeUnits) {
      while (value < character) {
        if (value > 1 && value * value <= character) {
          value *= value;
          code.write(square);
        } else {
          value++;
          code.write(up);
        }
      }
      code
        ..write(down * (value - character))
        ..write(print);
      value = character;
    }
    return Ok(TextOutput(code.toString()));
  }

  @override
  Result<ToolOutput> decode(DeadfishModel model, RunContext ctx) {
    return runDeadfish(model.input, model.commands).map((values) {
      if (values.isEmpty) return const TextOutput('');
      final numbers = TextOutput(values.join(' '));
      if (values.any((value) => value < 32 || value > 255)) return numbers;
      return SectionsOutput([
        (
          labelKey: 'program.output',
          output: TextOutput(String.fromCharCodes(values)),
        ),
        (labelKey: 'deadfish.numbers', output: numbers),
      ]);
    });
  }
}

ToolEntry createEntry() => const ToolEntry(DeadfishTool());
