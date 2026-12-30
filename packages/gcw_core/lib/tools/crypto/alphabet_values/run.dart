/// Buchstabenwerte: `HALLO` → `8 1 12 12 15` und zurück, dazu die Summen.
///
/// Zeichen außerhalb des Alphabets, auch Leerzeichen, und Zahlen ohne
/// Buchstaben stehen als `□` im Ergebnis, damit nichts unbemerkt verschwindet
/// (ERR-004). In den Summen zählen sie nicht.
library;

import '../../../alphabet_registry.g.dart';
import '../../../domain/alphabets/letter_values.dart';
import '../../../domain/crosstotals/output.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _unknown = '□';

final class AlphabetValuesTool extends CodecTool<AlphabetValuesModel> {
  const AlphabetValuesTool();

  @override
  ToolDefinition get definition => alphabetValuesDefinition;

  @override
  AlphabetValuesModel create(FieldValues values) => (
    input: values.text('input'),
    alphabet: values.alphabet('alphabet'),
    customAlphabet: values.text('custom_alphabet'),
    offset: values.integer('offset'),
    reverse: values.flag('reverse'),
    groups: values.mode == 'encode' && values.choice('calculation') == 'groups',
  );

  @override
  Result<ToolOutput> encode(AlphabetValuesModel model, RunContext ctx) =>
      _letters(model).map((alphabet) {
        final parts = letterParts(
          model.input,
          alphabet.values,
          caseSensitive: alphabet.caseSensitive,
        );
        return _output(
          [for (final part in parts) part.values?.join(' ') ?? _unknown]
              .join(' '),
          model.groups ? _groups(parts) : [parts],
        );
      });

  @override
  Result<ToolOutput> decode(AlphabetValuesModel model, RunContext ctx) =>
      _letters(model).map((alphabet) {
        final parts = <LetterPart>[
          for (final number in numbersIn(model.input, alphabet.values))
            (
              text: letterOfValue(number, alphabet.values) ?? _unknown,
              values: number == null ? null : [number],
            ),
        ];
        return _output(parts.map((part) => part.text).join(), [parts]);
      });

  /// Das gewählte oder eigene Alphabet, verschoben und umgedreht.
  static Result<({LetterValues values, bool caseSensitive})> _letters(
    AlphabetValuesModel model,
  ) {
    LetterValues adjust(LetterValues values) => adjustLetterValues(
      values,
      offset: model.offset,
      reverse: model.reverse,
    );
    if (model.alphabet == customAlphabet) {
      return parseLetterValues(
        model.customAlphabet,
        'custom_alphabet',
      ).map((values) => (values: adjust(values), caseSensitive: false));
    }
    final info = alphabets.firstWhere((a) => a.key == model.alphabet);
    return Ok((values: adjust(info.values), caseSensitive: info.caseSensitive));
  }

  /// Wortgruppen enden bei Zeichen ohne Wert.
  static List<List<LetterPart>> _groups(List<LetterPart> parts) {
    final groups = <List<LetterPart>>[[]];
    for (final part in parts) {
      if (part.values != null) {
        groups.last.add(part);
      } else if (groups.last.isNotEmpty) {
        groups.add([]);
      }
    }
    if (groups.last.isEmpty) groups.removeLast();
    return groups;
  }

  static ToolOutput _output(String result, List<List<LetterPart>> groups) {
    final totals = [
      for (final group in groups)
        CrosstotalGroup([
          for (final part in group) ...?part.values,
        ], text: group.map((part) => part.text).join()),
    ];
    // Ohne einen einzigen Wert gibt es nichts zu rechnen.
    if (totals.every((group) => group.values.isEmpty)) {
      return TextOutput(result);
    }
    return SectionsOutput([
      (labelKey: 'alphabet_values.result', output: TextOutput(result)),
      ...crosstotalSections(totals, CrosstotalKind.letters),
    ]);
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
