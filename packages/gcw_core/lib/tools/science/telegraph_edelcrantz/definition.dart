/// Klappentelegraf von Niclas Edelcrantz (Schweden, 1795): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const edelcrantzTelegraphDefinition = ToolDefinition(
  id: 'telegraph_edelcrantz',
  aliases: [ToolAlias('EdelcrantzTelegraph_telegraph_edelcrantz')],
  titleKey: 'tool.telegraph_edelcrantz',
  descriptionKey: 'telegraph_edelcrantz.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'code',
      'telegraph_edelcrantz.code',
      ChoiceFieldKind([
        Choice('year_1795', 'telegraph_edelcrantz.year_1795'),
        Choice('year_1808', 'telegraph_edelcrantz.year_1808'),
        Choice('museum', 'telegraph_edelcrantz.museum'),
      ]),
      defaultValue: 'year_1795',
    ),
    FieldSpec(
      'night',
      'telegraph_edelcrantz.night',
      FlagFieldKind(),
      defaultValue: false,
    ),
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
  keywords: ['telegraph_edelcrantz.keywords'],
  licenses: [
    ToolLicenseOnlineBook(
      author: 'Gerard J. Holzmann',
      title: 'The early history of data networks',
      publisher: 'John Wiley & Sons, Hoboken, New Jersey',
      isbn: '0-8186-6782-6',
      year: 2003,
      customComment: 'Page 139ff',
      sourceUrl:
          'https://archive.org/details/earlyhistoryofda0000holz/mode/2up',
    ),
    ToolLicenseOnlineBook(
      author: 'Silvia Rubio Hernández',
      title: 'Vapriikki Case: Design and Evaluation of an Interactive Mixed-Reality Museum Exhibit',
      customComment: 'Page 23ff',
      sourceUrl: 'https://web.archive.org/web/20240721203438/https://trepo.tuni.fi/bitstream/handle/10024/102557/1513599679.pdf?sequence=1&isAllowed=y',
    ),
    ToolLicenseOfflineBook(
      author: '?',
      title: 'Telegrafiske Chiffertabeller',
      year: 1808,
      privatePermission: ToolLicensePrivatePermission(
        author: 'Anders Lindeberg-Lindvet, Tekniska museet, Stockholm',
        medium: 'e-Mail',
        year: 2021,
        month: 10,
        day: 5,
      ),
    ),
  ],
);
