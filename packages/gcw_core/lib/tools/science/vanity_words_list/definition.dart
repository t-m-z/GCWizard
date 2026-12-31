/// Zahlwörter als Telefontasten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const vanityWordsListDefinition = ToolDefinition(
  id: 'vanity_words_list',
  aliases: [ToolAlias('VanityWordsList_vanity_words_list')],
  titleKey: 'tool.vanity_words_list',
  descriptionKey: 'vanity_words_list.description',
  exampleKey: 'vanity_words_list.example',
  category: 'science',
  body: FormBody([phoneWordLanguageField]),
  keywords: ['vanity_words_list.keywords'],
);
