/// Slash & Pipe: Buchstaben aus geraden und schrägen Strichen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const slashAndPipeDefinition = ToolDefinition(
  id: 'slash_and_pipe',
  aliases: [ToolAlias('SlashAndPipe_slash_and_pipe')],
  titleKey: 'tool.slash_and_pipe',
  descriptionKey: 'slash_and_pipe.description',
  exampleKey: 'slash_and_pipe.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'slash_and_pipe.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'table',
      'slash_and_pipe.table',
      ChoiceFieldKind([
        Choice('common', 'slash_and_pipe.table_common'),
        Choice('underland', 'slash_and_pipe.table_underland'),
        Choice('codeofclaw', 'slash_and_pipe.table_codeofclaw'),
      ]),
      defaultValue: 'common',
    ),
    FieldSpec(
      'slash',
      'slash_and_pipe.slash',
      TextFieldKind(),
      defaultValue: '/',
    ),
    FieldSpec(
      'pipe',
      'slash_and_pipe.pipe',
      TextFieldKind(),
      defaultValue: '|',
    ),
    FieldSpec(
      'backslash',
      'slash_and_pipe.backslash',
      TextFieldKind(),
      defaultValue: r'\',
    ),
  ]),
  keywords: ['slash_and_pipe.keywords'],
);
