/// Deadfish: vier Befehle, ein Wert: das Tool.
library;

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
    final values = <int>[];
    var value = 0;
    for (final sign in model.input.toLowerCase().split('')) {
      switch (model.commands.indexOf(sign)) {
        case 0:
          value++;
        case 1:
          value--;
        case 2:
          // Größeres kann der Browser nicht genau rechnen.
          if (value > 90000000) {
            return const Err(
              AppException('error_deadfish_large', fields: {'field': 'input'}),
            );
          }
          value *= value;
        case 3:
          values.add(value);
      }
      // So steht es in der Beschreibung: Nur genau diese Werte werden null.
      if (value == 256 || value == -1) value = 0;
    }
    if (values.isEmpty) return const Ok(TextOutput(''));
    final numbers = TextOutput(values.join(' '));
    if (values.any((value) => value < 32 || value > 255)) return Ok(numbers);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'program.output',
          output: TextOutput(String.fromCharCodes(values)),
        ),
        (labelKey: 'deadfish.numbers', output: numbers),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(DeadfishTool());
