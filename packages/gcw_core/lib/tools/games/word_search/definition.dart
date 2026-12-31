/// Wörter in einem Buchstabengitter suchen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const wordSearchDefinition = ToolDefinition(
  id: 'word_search',
  aliases: [ToolAlias('WordSearch_word_search')],
  titleKey: 'tool.word_search',
  descriptionKey: 'word_search.description',
  category: 'games',
  body: FormBody([
    FieldSpec('grid', 'word_search.grid', TextFieldKind(multiline: true)),
    FieldSpec(
      'words',
      'word_search.words',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    FieldSpec(
      'horizontal',
      'word_search.horizontal',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'vertical',
      'word_search.vertical',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'diagonal',
      'word_search.diagonal',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'reverse',
      'word_search.reverse',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'gaps',
      'word_search.gaps',
      ChoiceFieldKind([
        Choice('keep', 'word_search.gaps_keep'),
        Choice('down', 'word_search.gaps_down'),
        Choice('up', 'word_search.gaps_up'),
        Choice('left', 'word_search.gaps_left'),
        Choice('right', 'word_search.gaps_right'),
      ]),
      defaultValue: 'keep',
    ),
  ]),
  keywords: ['word_search.keywords'],
);
