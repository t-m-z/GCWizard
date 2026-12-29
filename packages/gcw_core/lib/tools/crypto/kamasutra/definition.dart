/// Kamasutra-Chiffre: Buchstaben beider Alphabethälften tauschen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const kamasutraDefinition = ToolDefinition(
  id: 'kamasutra',
  aliases: [ToolAlias('Kamasutra_kamasutra')],
  titleKey: 'tool.kamasutra',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'kamasutra.input', TextFieldKind(multiline: true)),
    lettersField,
    customLettersField,
  ]),
  keywords: ['kamasutra.keywords'],
);
