/// Buchstabenwerte: Metadaten. Das Alphabet ist ein eigenes Feld, damit jedes
/// Alphabet aus dem Erweiterungspunkt sofort wählbar ist (EXT-040).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const alphabetValuesDefinition = ToolDefinition(
  id: 'alphabet_values',
  aliases: [
    ToolAlias('alphabetvalues'),
    ToolAlias('AlphabetValues_alphabetvalues'),
  ],
  titleKey: 'tool.alphabet_values',
  descriptionKey: 'alphabet_values.description',
  exampleKey: 'alphabet_values.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.values,
  body: FormBody([
    FieldSpec('input', 'alphabet_values.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'alphabet',
      'alphabet_values.alphabet',
      AlphabetFieldKind(custom: true),
      defaultValue: 'az',
    ),
    FieldSpec(
      'custom_alphabet',
      'alphabet_values.custom',
      TextFieldKind(multiline: true),
      defaultValue: '',
      when: ShowWhen('alphabet', {'custom'}),
    ),
    FieldSpec(
      'offset',
      'alphabet_values.offset',
      IntegerFieldKind(min: -1000000, max: 1000000),
      defaultValue: 0,
    ),
    FieldSpec(
      'reverse',
      'alphabet_values.reverse',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'calculation',
      'alphabet_values.calculation',
      ChoiceFieldKind([
        Choice('text', 'alphabet_values.calculation_text'),
        Choice('groups', 'alphabet_values.calculation_groups'),
      ]),
      defaultValue: 'text',
      mode: 'encode',
    ),
  ]),
  savedInputs: SavedInputs(
    ['custom_alphabet'],
    onOpen: {'alphabet': customAlphabet},
    shared: 'alphabets',
  ),
  keywords: [
    'alphabet_values.keywords',
  ], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.letter_codes'],
  order: 20,
  opensTools: ['rotation_rot13'], // Ergebnis-Eingabe in ROT-13 öffnen (NAV-023)
);
