/// ROT-X: alle Buchstaben wandern um denselben Wert: das Tool.
library;

import '../../../domain/alphabets/letters.dart';
import '../../../domain/rotation/rotation.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RotationGeneralTool extends CalcTool<RotationGeneralModel> {
  const RotationGeneralTool();

  @override
  ToolDefinition get definition => rotationGeneralDefinition;

  @override
  RotationGeneralModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.integer('key'),
    alphabet: values.choice('alphabet'),
    customAlphabet: values.text('custom_alphabet'),
  );

  @override
  Result<ToolOutput> run(RotationGeneralModel model, RunContext ctx) =>
      lettersOf(model.alphabet, model.customAlphabet).map((letters) {
        String shift(int key) =>
            rotateText(model.input, key, alphabet: letters);
        return SectionsOutput([
          (labelKey: 'letters.shifted', output: TextOutput(shift(model.key))),
          (
            labelKey: 'letters.reverse_key',
            output: TextOutput('${-model.key % letters.length}'),
          ),
          (labelKey: 'letters.reverse', output: TextOutput(shift(-model.key))),
        ]);
      });
}

ToolEntry createEntry() => const ToolEntry(RotationGeneralTool());
