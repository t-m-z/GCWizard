/// Playfair-Chiffre: Buchstabenpaare im Quadrat: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const playfairDefinition = ToolDefinition(
  id: 'playfair',
  aliases: [ToolAlias('Playfair_playfair')],
  titleKey: 'tool.playfair',
  descriptionKey: 'playfair.description',
  exampleKey: 'playfair.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'playfair.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'playfair.key', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'merge',
      'square.merge',
      ChoiceFieldKind([
        Choice('j_i', 'square.merge_j_i'),
        Choice('w_vv', 'square.merge_w_vv'),
        Choice('c_k', 'square.merge_c_k'),
      ]),
      defaultValue: 'j_i',
    ),
  ]),
  keywords: ['playfair.keywords'],
);
