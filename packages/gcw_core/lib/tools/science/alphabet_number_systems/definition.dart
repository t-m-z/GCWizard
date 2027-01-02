/// Hebräische und milesische Zahlen: Metadaten einer Familie (TOOL-013). Beide
/// schreiben Hunderter, Zehner und Einer mit je einem Buchstaben.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const alphabetNumberSystemsDefinition = ToolDefinition(
  id: 'alphabet_number_systems',
  aliases: [
    ToolAlias('hebrew_numbers', {'member': 'hebrew'}),
    ToolAlias('HebrewNumberSystem_hebrew_numbers', {'member': 'hebrew'}),
    ToolAlias('milesian_numbers', {'member': 'milesian'}),
    ToolAlias('MilesianNumberSystem_milesian_numbers', {'member': 'milesian'}),
  ],
  titleKey: 'tool.alphabet_number_systems',
  descriptionKey: 'alphabet_number_systems.description',
  category: 'science',
  codec: true,
  codecLabels: CodecLabels.letters,
  body: FamilyBody(
    [
      Choice(
        'hebrew',
        'member.alphabet_number_systems_hebrew',
        descriptionKey: 'member.alphabet_number_systems_hebrew.description',
        exampleKey: 'member.alphabet_number_systems_hebrew.example',
        keywords: ['alphabet_number_systems.hebrew.keywords'],
      ),
      Choice(
        'milesian',
        'member.alphabet_number_systems_milesian',
        descriptionKey: 'member.alphabet_number_systems_milesian.description',
        exampleKey: 'member.alphabet_number_systems_milesian.example',
        keywords: ['alphabet_number_systems.milesian.keywords'],
      ),
    ],
    [
      FieldSpec(
        'number',
        'alphabet_number_systems.number',
        IntegerFieldKind(min: 1, max: 999),
        defaultValue: 1,
        mode: 'encode',
      ),
      FieldSpec(
        'letters',
        'alphabet_number_systems.letters',
        TextFieldKind(),
        mode: 'decode',
      ),
    ],
  ),
  keywords: ['alphabet_number_systems.keywords'],
);
