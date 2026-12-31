/// Authentisieren mit der Sprechtafel der Bundeswehr: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const bundeswehrTalkingboardAuthDefinition = ToolDefinition(
  id: 'bundeswehr_talkingboard_auth',
  aliases: [
    ToolAlias(
      'BundeswehrTalkingBoardAuthentification_bundeswehr_talkingboard_auth',
    ),
  ],
  titleKey: 'tool.bundeswehr_talkingboard_auth',
  descriptionKey: 'bundeswehr_talkingboard_auth.description',
  exampleKey: 'bundeswehr_talkingboard_auth.example',
  category: 'crypto',
  body: FormBody([
    FieldSpec(
      'task',
      'bundeswehr_talkingboard_auth.task',
      ChoiceFieldKind([
        Choice('check', 'bundeswehr_talkingboard_auth.task_check'),
        Choice('create', 'bundeswehr_talkingboard_auth.task_create'),
      ]),
      defaultValue: 'check',
    ),
    FieldSpec(
      'call_sign',
      'bundeswehr_talkingboard_auth.call_sign',
      TextFieldKind(),
    ),
    FieldSpec(
      'letter',
      'bundeswehr_talkingboard_auth.letter',
      ChoiceFieldKind([
        Choice('v', 'bundeswehr_talkingboard_auth.v'),
        Choice('w', 'bundeswehr_talkingboard_auth.w'),
        Choice('x', 'bundeswehr_talkingboard_auth.x'),
        Choice('y', 'bundeswehr_talkingboard_auth.y'),
        Choice('z', 'bundeswehr_talkingboard_auth.z'),
      ]),
      defaultValue: 'v',
    ),
    FieldSpec(
      'code',
      'bundeswehr_talkingboard_auth.code',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('task', {'check'}),
    ),
    FieldSpec(
      'sign_letter',
      'bundeswehr_talkingboard_auth.sign_letter',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('task', {'create'}),
    ),
    FieldSpec(
      'columns',
      'talking_board.columns',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec('rows', 'talking_board.rows', TextFieldKind(), defaultValue: ''),
    FieldSpec(
      'table',
      'talking_board.table',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    seedField,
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
  keywords: ['bundeswehr_talkingboard_auth.keywords'],
);
