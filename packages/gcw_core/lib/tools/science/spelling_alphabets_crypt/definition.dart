/// Buchstabieren mit einer Buchstabiertafel: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const spellingAlphabetsCryptDefinition = ToolDefinition(
  id: 'spelling_alphabets_crypt',
  aliases: [ToolAlias('SpellingAlphabetsCrypt_spelling_alphabets_crypt')],
  titleKey: 'tool.spelling_alphabets_crypt',
  descriptionKey: 'spelling_alphabets_crypt.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'spelling_alphabets_crypt.input',
      TextFieldKind(multiline: true),
    ),
    spellingAlphabetField,
  ]),
  keywords: ['spelling_alphabets_crypt.keywords'],
);
