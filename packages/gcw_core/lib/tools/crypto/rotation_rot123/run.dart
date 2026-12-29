/// ROT-123: Der erste Buchstabe wandert um 1, der zweite um 2: das Tool.
library;

import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class Rot123Tool extends CalcTool<Rot123Model> {
  const Rot123Tool();

  @override
  ToolDefinition get definition => rot123Definition;

  @override
  Rot123Model create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> run(Rot123Model model, RunContext ctx) {
    String shift({required bool decrypt}) => vigenere(
      model.input,
      vigenereShifts(latinLetters, latinLetters, firstValue: 1),
      decrypt: decrypt,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'letters.shifted',
          output: TextOutput(shift(decrypt: false)),
        ),
        (labelKey: 'letters.reverse', output: TextOutput(shift(decrypt: true))),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(Rot123Tool());
