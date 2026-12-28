/// Buchstabenwerte: Wert je Buchstabe und Summe, z. B. `HALLO` → `8 1 12 12 15 = 48`.
///
/// Zeichen außerhalb des Alphabets (Leerzeichen, Ziffern) zählen nicht. Das
/// ist das dokumentierte Verhalten des Tools; das Ergebnis nennt ihre Anzahl,
/// damit nichts unbemerkt verschwindet (ERR-004).
library;

import '../../../alphabet_registry.g.dart';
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
  AlphabetValuesModel create(FieldValues values) =>
      (input: values.text('input'), alphabet: values.alphabet('alphabet'));

  @override
  Result<ToolOutput> run(AlphabetValuesModel model, RunContext ctx) {
    final alphabet = alphabets.firstWhere((a) => a.key == model.alphabet);
    final values = <int>[];
    var skipped = 0;
    // `characters` wäre für Emojis genauer; für Buchstaben reichen Runen.
    for (final rune in model.input.runes) {
      final value = alphabet.valueOf(String.fromCharCode(rune));
      if (value == null) {
        if (rune != 0x20) skipped++;
      } else {
        values.add(value);
      }
    }
    final sum = values.fold(0, (a, b) => a + b);
    final note = skipped == 0 ? '' : '  (+$skipped ?)';
    return Ok(TextOutput('${values.join(' ')} = $sum$note'));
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
