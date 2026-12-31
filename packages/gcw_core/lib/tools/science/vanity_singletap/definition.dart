/// Eine Telefontaste je Buchstabe: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const vanitySingletapDefinition = ToolDefinition(
  id: 'vanity_singletap',
  aliases: [ToolAlias('VanitySingletap_vanity_singletap')],
  titleKey: 'tool.vanity_singletap',
  descriptionKey: 'vanity_singletap.description',
  exampleKey: 'vanity_singletap.example',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'input',
      'vanity_singletap.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'space',
      'vanity_singletap.space',
      ChoiceFieldKind([
        Choice('0', 'vanity_singletap.space_0'),
        Choice('1', 'vanity_singletap.space_1'),
        Choice('hash', 'vanity_singletap.space_hash'),
        Choice('asterisk', 'vanity_singletap.space_asterisk'),
      ]),
      defaultValue: '0',
    ),
  ]),
  keywords: ['vanity_singletap.keywords'],
);
