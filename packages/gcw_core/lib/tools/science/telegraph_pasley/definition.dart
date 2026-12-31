/// Telegraf von Charles William Pasley mit zwei Armen (1807): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const pasleyTelegraphDefinition = ToolDefinition(
  id: 'telegraph_pasley',
  aliases: [ToolAlias('PasleyTelegraph_telegraph_pasley')],
  titleKey: 'tool.telegraph_pasley',
  descriptionKey: 'telegraph_pasley.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'telegraph.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'segments',
      'telegraph.signs',
      DisplayFieldKind(),
      mode: 'decode',
    ),
  ]),
  keywords: ['telegraph_pasley.keywords'],
  licenses: [
    ToolLicenseOfflineBook(
      author: 'Fred B. Wrixon',
      title: 'Geheimsprachen',
      publisher: 'Könemann-Verlag',
      isbn: '978-3-8331-2562-1',
      customComment: 'S. 450',
    ),
  ],
);
