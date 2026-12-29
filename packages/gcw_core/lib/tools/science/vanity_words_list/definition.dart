/// Zahlwörter als Telefontasten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const vanityWordsListDefinition = ToolDefinition(
  id: 'vanity_words_list',
  aliases: [ToolAlias('VanityWordsList_vanity_words_list')],
  titleKey: 'tool.vanity_words_list',
  category: 'science',
  body: FormBody([phoneWordLanguageField]),
  keywords: ['vanity_words_list.keywords'],
);
