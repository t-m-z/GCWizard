/// Eine Buchstabiertafel als Liste: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const spellingAlphabetsListDefinition = ToolDefinition(
  id: 'spelling_alphabets_list',
  aliases: [ToolAlias('SpellingAlphabetsList_spelling_alphabets_list')],
  titleKey: 'tool.spelling_alphabets_list',
  descriptionKey: 'spelling_alphabets_list.description',
  category: 'science',
  body: FormBody([spellingAlphabetField]),
  keywords: ['spelling_alphabets_list.keywords'],
);
