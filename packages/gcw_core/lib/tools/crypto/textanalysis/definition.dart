/// Zeichen und Wörter zählen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const textAnalysisDefinition = ToolDefinition(
  id: 'textanalysis',
  aliases: [ToolAlias('TextAnalysis_textanalysis')],
  titleKey: 'tool.textanalysis',
  descriptionKey: 'textanalysis.description',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'textanalysis.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'groups',
      'textanalysis.groups',
      MultiFieldKind([
        Choice('letters', 'textanalysis.groups_letters'),
        Choice('digits', 'textanalysis.groups_digits'),
        Choice('special', 'textanalysis.groups_special'),
        Choice('whitespace', 'textanalysis.groups_whitespace'),
        Choice('control', 'textanalysis.groups_control'),
      ]),
      defaultValue: ['letters', 'digits', 'special', 'whitespace', 'control'],
    ),
    FieldSpec(
      'case_sensitive',
      'textanalysis.case_sensitive',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'grouped',
      'textanalysis.grouped',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec(
      'sort',
      'textanalysis.sort',
      ChoiceFieldKind([
        Choice('alphabet', 'textanalysis.sort_alphabet'),
        Choice('count', 'textanalysis.sort_count'),
      ]),
      defaultValue: 'alphabet',
    ),
  ]),
  keywords: ['textanalysis.keywords'],
);
