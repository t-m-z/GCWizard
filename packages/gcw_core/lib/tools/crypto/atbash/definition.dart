/// Atbasch: Metadaten (TOOL-002). Beide Richtungen sind gleich, darum kein Codec.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Lateinisches Alphabet: A ↔ Z.
const atbashModern = 'modern';

/// Hebräisches Alphabet in lateinischer Umschrift.
const atbashHistoric = 'historic';

const atbashDefinition = ToolDefinition(
  id: 'atbash',
  aliases: [ToolAlias('Atbash_atbash'), ToolAlias('atbasch')],
  titleKey: 'tool.atbash',
  descriptionKey: 'atbash.description',
  exampleKey: 'atbash.example',
  category: 'crypto',

  body: FormBody([
    FieldSpec('input', 'atbash.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'alphabet',
      'atbash.alphabet',
      ChoiceFieldKind([
        Choice(atbashModern, 'atbash.alphabet.modern'),
        Choice(atbashHistoric, 'atbash.alphabet.historic'),
      ]),
      defaultValue: atbashModern,
    ),
  ]),
  keywords: ['atbash.keywords'],
);
