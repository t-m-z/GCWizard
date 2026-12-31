/// Zahlwörter einer Sprache in einem Text finden: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const numeralWordsTextsearchDefinition = ToolDefinition(
  id: 'numeralwords_textsearch',
  aliases: [ToolAlias('NumeralWordsTextSearch_numeralwords_textsearch')],
  titleKey: 'tool.numeralwords_textsearch',
  descriptionKey: 'numeralwords_textsearch.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec(
      'input',
      'numeralwords_textsearch.input',
      TextFieldKind(multiline: true),
    ),
    numeralWordLanguageField,
    numeralWordSearchField,
    FieldSpec(
      'numbers',
      'numeralwords_textsearch.numbers',
      FlagFieldKind(),
      defaultValue: false,
    ),
  ]),
  keywords: ['numeralwords_textsearch.keywords'],
);
