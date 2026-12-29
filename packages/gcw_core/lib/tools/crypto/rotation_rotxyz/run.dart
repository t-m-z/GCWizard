/// ROT-XYZ: jeder Buchstabe wandert um einen anderen Wert: das Tool.
library;

import '../../../domain/alphabets/letters.dart';
import '../../../domain/vigenere/vigenere.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RotXyzTool extends CalcTool<RotXyzModel> {
  const RotXyzTool();

  @override
  ToolDefinition get definition => rotXyzDefinition;

  @override
  RotXyzModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    alphabet: values.choice('alphabet'),
    customAlphabet: values.text('custom_alphabet'),
  );

  @override
  Result<ToolOutput> run(RotXyzModel model, RunContext ctx) =>
      lettersOf(model.alphabet, model.customAlphabet).flatMap((letters) {
        Result<String> shift({required bool decrypt}) => vigenereText(
          model.input,
          model.key,
          letters: letters,
          firstValue: 1,
          decrypt: decrypt,
        );
        return shift(decrypt: false).flatMap(
          (forward) => shift(decrypt: true).map(
            (back) => SectionsOutput([
              (labelKey: 'letters.shifted', output: TextOutput(forward)),
              (labelKey: 'letters.reverse', output: TextOutput(back)),
            ]),
          ),
        );
      });
}

ToolEntry createEntry() => const ToolEntry(RotXyzTool());
