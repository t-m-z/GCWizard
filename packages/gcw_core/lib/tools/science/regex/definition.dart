/// Regulären Ausdruck auf einen Text anwenden: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const regexDefinition = ToolDefinition(
  id: 'regex',
  aliases: [ToolAlias('RegEx_regex')],
  titleKey: 'tool.regex',
  descriptionKey: 'regex.description',
  category: 'science',
  body: FormBody([
    FieldSpec('input', 'regex.input', TextFieldKind(multiline: true)),
    FieldSpec('pattern', 'regex.pattern', TextFieldKind()),
    FieldSpec(
      'multi_line',
      'regex.multi_line',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'case_sensitive',
      'regex.case_sensitive',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec('unicode', 'regex.unicode', FlagFieldKind(), defaultValue: false),
    FieldSpec('dot_all', 'regex.dot_all', FlagFieldKind(), defaultValue: false),
  ]),
  keywords: ['regex.keywords'],
);
