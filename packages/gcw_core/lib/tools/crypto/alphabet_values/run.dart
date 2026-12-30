/// Buchstabenwerte: Wert je Buchstabe und Summe, z. B. `HALLO` → `8 1 12 12 15 = 48`.
///
/// Zeichen außerhalb des Alphabets (Leerzeichen, Ziffern) zählen nicht. Das
/// ist das dokumentierte Verhalten des Tools; das Ergebnis nennt ihre Anzahl,
/// damit nichts unbemerkt verschwindet (ERR-004).
library;

import '../../../alphabet_registry.g.dart';
import '../../../domain/alphabets/letter_values.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AlphabetValuesTool extends CalcTool<AlphabetValuesModel> {
  const AlphabetValuesTool();

  @override
  ToolDefinition get definition => alphabetValuesDefinition;

  @override
  AlphabetValuesModel create(FieldValues values) => (
    input: values.text('input'),
    alphabet: values.alphabet('alphabet'),
    customAlphabet: values.text('custom_alphabet'),
  );

  @override
  Result<ToolOutput> run(AlphabetValuesModel model, RunContext ctx) {
    if (model.alphabet == customAlphabet) {
      return parseLetterValues(
        model.customAlphabet,
        'custom_alphabet',
      ).map((letters) => _output(valuesOfText(model.input, letters)));
    }
    final alphabet = alphabets.firstWhere((a) => a.key == model.alphabet);
    return Ok(
      _output(
        valuesOfText(model.input, {
          for (final MapEntry(:key, :value) in alphabet.values.entries)
            key: [value],
        }, caseSensitive: alphabet.caseSensitive),
      ),
    );
  }

  ToolOutput _output(({List<int> values, int skipped}) result) {
    final (:values, :skipped) = result;
    final sum = values.fold(0, (a, b) => a + b);
    final note = skipped == 0 ? '' : '  (+$skipped ?)';
    return TextOutput('${values.join(' ')} = $sum$note');
  }

  /// Eingabetext in ROT-13 weiterbearbeiten (NAV-023, ADR-0048).
  @override
  List<OpenToolAction> openActions(
    AlphabetValuesModel model,
    ToolOutput output,
  ) => [
    OpenToolAction('rotation_rot13', {'input': model.input}),
  ];
}

ToolEntry createEntry() => const ToolEntry(AlphabetValuesTool());
