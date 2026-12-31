/// Affine Chiffre: Metadaten (TOOL-002). Schlüssel A braucht einen Kehrwert modulo 26;
/// darum stehen nur diese zwölf Werte zur Wahl.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const affineDefinition = ToolDefinition(
  id: 'affine',
  aliases: [ToolAlias('Affine_affine')],
  titleKey: 'tool.affine',
  descriptionKey: 'affine.description',
  exampleKey: 'affine.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'affine.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'key_a',
      'affine.key_a',
      ChoiceFieldKind([
        Choice('1', 'affine.key_a.1'),
        Choice('3', 'affine.key_a.3'),
        Choice('5', 'affine.key_a.5'),
        Choice('7', 'affine.key_a.7'),
        Choice('9', 'affine.key_a.9'),
        Choice('11', 'affine.key_a.11'),
        Choice('15', 'affine.key_a.15'),
        Choice('17', 'affine.key_a.17'),
        Choice('19', 'affine.key_a.19'),
        Choice('21', 'affine.key_a.21'),
        Choice('23', 'affine.key_a.23'),
        Choice('25', 'affine.key_a.25'),
      ]),
      defaultValue: '1',
    ),
    FieldSpec(
      'key_b',
      'affine.key_b',
      IntegerFieldKind(min: 0, max: 25),
      defaultValue: 0,
    ),
  ]),
  keywords: ['affine.keywords'],
);
