/// Solitaire: Stromchiffre mit einem Kartenspiel: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const solitaireDefinition = ToolDefinition(
  id: 'solitaire',
  aliases: [ToolAlias('Solitaire_solitaire')],
  titleKey: 'tool.solitaire',
  descriptionKey: 'solitaire.description',
  exampleKey: 'solitaire.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'solitaire.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'solitaire.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['solitaire.keywords'],
);
