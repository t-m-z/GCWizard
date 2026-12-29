/// Kamasutra-Chiffre: Buchstaben beider Alphabethälften tauschen: das Tool.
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

final class KamasutraTool extends CalcTool<KamasutraModel> {
  const KamasutraTool();

  @override
  ToolDefinition get definition => kamasutraDefinition;

  @override
  KamasutraModel create(FieldValues values) => (
    input: values.text('input'),
    alphabet: values.choice('alphabet'),
    customAlphabet: values.text('custom_alphabet'),
  );

  @override
  Result<ToolOutput> run(KamasutraModel model, RunContext ctx) =>
      lettersOf(model.alphabet, model.customAlphabet).map((letters) {
        // Bei ungerader Länge hat der letzte Buchstabe keinen Partner.
        final half = letters.length ~/ 2;
        return TextOutput(
          half == 0
              ? model.input
              : rotateText(
                  model.input,
                  half,
                  alphabet: letters.substring(0, 2 * half),
                ),
        );
      });
}

ToolEntry createEntry() => const ToolEntry(KamasutraTool());
