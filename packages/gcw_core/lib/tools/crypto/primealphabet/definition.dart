/// Primzahl-Alphabet: A ist die erste Primzahl, B die zweite: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const primeAlphabetDefinition = ToolDefinition(
  id: 'primealphabet',
  aliases: [ToolAlias('PrimeAlphabet_primealphabet')],
  titleKey: 'tool.primealphabet',
  descriptionKey: 'primealphabet.description',
  exampleKey: 'primealphabet.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'primealphabet.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'first',
      'primealphabet.first',
      IntegerFieldKind(min: 2, max: 99999),
      defaultValue: 2,
    ),
    FieldSpec(
      'last',
      'primealphabet.last',
      IntegerFieldKind(min: 2, max: 99999),
      defaultValue: 101,
      mode: 'encode',
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
  ]),
  keywords: ['primealphabet.keywords'],
);
