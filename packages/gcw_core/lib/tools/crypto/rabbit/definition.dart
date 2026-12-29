/// Rabbit: Stromchiffre: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const rabbitDefinition = ToolDefinition(
  id: 'rabbit',
  aliases: [ToolAlias('Rabbit_rabbit')],
  titleKey: 'tool.rabbit',
  category: 'crypto',
  body: FormBody([
    FieldSpec('input', 'rabbit.input', TextFieldKind(multiline: true)),
    byteCipherInputFormat,
    byteCipherKey,
    byteCipherKeyFormat,
    byteCipherIv,
    byteCipherIvFormat,
    byteCipherOutputFormat,
  ]),
  keywords: ['rabbit.keywords'],
);
