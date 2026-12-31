/// Verschleiern mit der Sprechtafel der Bundeswehr: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const bundeswehrTalkingboardCodeDefinition = ToolDefinition(
  id: 'bundeswehr_talkingboard_code',
  aliases: [
    ToolAlias('BundeswehrTalkingBoardObfuscation_bundeswehr_talkingboard_code'),
  ],
  titleKey: 'tool.bundeswehr_talkingboard_code',
  descriptionKey: 'bundeswehr_talkingboard_code.description',
  exampleKey: 'bundeswehr_talkingboard_code.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'bundeswehr_talkingboard_code.input',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'columns',
      'talking_board.columns',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec('rows', 'talking_board.rows', TextFieldKind(), defaultValue: ''),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
    FieldSpec(
      'file',
      'talking_board.file',
      FileFieldKind(
        extensions: ['json', 'txt'],
        mimeTypes: ['application/json', 'text/plain'],
        maxBytes: 1048576,
        optional: true,
      ),
    ),
  ]),
  keywords: ['bundeswehr_talkingboard_code.keywords'],
);
