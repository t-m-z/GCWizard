/// Zahlwörter in Telefontasten finden: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const vanityWordsSearchDefinition = ToolDefinition(
  id: 'vanity_words_search',
  aliases: [ToolAlias('VanityWordsTextSearch_vanity_words_search')],
  titleKey: 'tool.vanity_words_search',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'input',
      'vanity_words_search.input',
      TextFieldKind(multiline: true),
    ),
    phoneWordLanguageField,
  ]),
  keywords: ['vanity_words_search.keywords'],
);
