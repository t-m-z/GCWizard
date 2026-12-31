/// Klappentelegraf von Ole Ohlsen (Norwegen, 1808): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ohlsenTelegraphDefinition = ToolDefinition(
  id: 'telegraph_ohlsen',
  aliases: [ToolAlias('OhlsenTelegraph_telegraph_ohlsen')],
  titleKey: 'tool.telegraph_ohlsen',
  descriptionKey: 'telegraph_ohlsen.description',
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
  keywords: ['telegraph_ohlsen.keywords'],
  licenses: [
    ToolLicenseOfflineBook(
      author: 'Ole Ohlsen',
      title: 'Den Optiske Telegraf',
      year: 1808,
      privatePermission: ToolLicensePrivatePermission(
        author: 'Anne Solberg, Museumsbibliotekar, Norsk Teknisk Museum',
        medium: 'e-Mail',
        year: 2021,
        month: 10,
        day: 28,
      ),
    ),
  ],
);
