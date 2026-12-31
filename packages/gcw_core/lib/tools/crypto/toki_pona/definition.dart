/// Toki Pona: Zahlen und Buchstaben als Wörter: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const tokiPonaDefinition = ToolDefinition(
  id: 'toki_pona',
  aliases: [ToolAlias('TokiPona_toki_pona')],
  titleKey: 'tool.toki_pona',
  descriptionKey: 'toki_pona.description',
  exampleKey: 'toki_pona.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'toki_pona.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'coding',
      'toki_pona.coding',
      ChoiceFieldKind([
        Choice('digits', 'toki_pona.digits'),
        Choice('numbers', 'toki_pona.numbers'),
        Choice('letters', 'toki_pona.letters'),
      ]),
      defaultValue: 'digits',
      mode: 'encode',
    ),
  ]),
  keywords: ['toki_pona.keywords'],
);
