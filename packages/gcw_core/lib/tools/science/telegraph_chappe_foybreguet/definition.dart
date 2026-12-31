/// Nadeltelegraf von Alphonse Foy und Louis Breguet (Frankreich, 1840): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const foyBreguetTelegraphDefinition = ToolDefinition(
  id: 'telegraph_chappe_foybreguet',
  aliases: [ToolAlias('FoyBreguetTelegraph_telegraph_chappe_foybreguet')],
  titleKey: 'tool.telegraph_chappe_foybreguet',
  descriptionKey: 'telegraph_chappe_foybreguet.description',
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
  keywords: ['telegraph_chappe_foybreguet.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'commons.wikimedia.org and contributors',
      title: 'Foy–Breguet telegraph',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Foy%E2%80%93Breguet_telegraph&oldid=1169555630',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
