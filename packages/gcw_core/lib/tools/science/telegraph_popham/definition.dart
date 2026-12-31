/// Telegraf von Home Riggs Popham mit zwei Armen (1816): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const pophamTelegraphDefinition = ToolDefinition(
  id: 'telegraph_popham',
  aliases: [ToolAlias('PophamTelegraph_telegraph_popham')],
  titleKey: 'tool.telegraph_popham',
  descriptionKey: 'telegraph_popham.description',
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
  keywords: ['telegraph_popham.keywords'],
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
