/// Zahlwörter aller Sprachen in einem Text finden: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const numeralWordsIdentifyLanguagesDefinition = ToolDefinition(
  id: 'numeralwords_identify_languages',
  aliases: [
    ToolAlias('NumeralWordsIdentifyLanguages_numeralwords_identify_languages'),
  ],
  titleKey: 'tool.numeralwords_identify_languages',
  descriptionKey: 'numeralwords_identify_languages.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec(
      'input',
      'numeralwords_identify_languages.input',
      TextFieldKind(multiline: true),
    ),
    numeralWordSearchField,
  ]),
  keywords: ['numeralwords_identify_languages.keywords'],
);
