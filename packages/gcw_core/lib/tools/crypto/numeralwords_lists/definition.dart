/// Zahlwörter einer Sprache: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const numeralWordsListsDefinition = ToolDefinition(
  id: 'numeralwords_lists',
  aliases: [ToolAlias('NumeralWordsLists_numeralwords_lists')],
  titleKey: 'tool.numeralwords_lists',
  descriptionKey: 'numeralwords_lists.description',
  category: 'crypto',
  body: FormBody([numeralWordLanguageField]),
  keywords: ['numeralwords_lists.keywords'],
);
