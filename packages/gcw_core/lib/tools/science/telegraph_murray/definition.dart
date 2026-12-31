/// Klappentelegraf von George Murray (England, 1795): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const murrayTelegraphDefinition = ToolDefinition(
  id: 'telegraph_murray',
  aliases: [ToolAlias('MurrayTelegraph_telegraph_murray')],
  titleKey: 'tool.telegraph_murray',
  descriptionKey: 'telegraph_murray.description',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'code',
      'telegraph_murray.code',
      ChoiceFieldKind([
        Choice('royal_navy', 'telegraph_murray.royal_navy'),
        Choice('fischer_2003', 'telegraph_murray.fischer_2003'),
        Choice('fischer_2007', 'telegraph_murray.fischer_2007'),
        Choice('roucoux', 'telegraph_murray.roucoux'),
        Choice('toolbox_2', 'telegraph_murray.toolbox_2'),
        Choice('toolbox_3', 'telegraph_murray.toolbox_3'),
      ]),
      defaultValue: 'royal_navy',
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
  keywords: ['telegraph_murray.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Helmar Fischer',
      title: 'Informationen übertragen - nicht mit der großen Klappe sondern mit sechs kleinen Klappen ... der Klappentelegraph',
      privatePermission: ToolLicensePrivatePermission(
        medium: 'e-Mail',
        year: 2021,
        month: 7,
        day: 23,
      ),
      sourceUrl: 'https://web.archive.org/web/20240721211725/https://cms.sachsen.schule/typoecke2/typo-experimente/informationuebertragung-mit-dem-klappentelegraph/',
    ),
    ToolLicenseOnlineArticle(
      author: 'John Buckledee, Chairman, Dunstable and District Local History Society on behalf of Mrs Omer Roucoux',
      title: 'Dunstable Signalling Station',
      privatePermission: ToolLicensePrivatePermission(
        medium: 'e-Mail',
        year: 2021,
        month: 12,
        day: 13,
      ),
      sourceUrl: 'https://web.archive.org/web/20240727121255/https://virtual-library.culturalservices.net/webingres/bedfordshire/vlib/0.digitised_resources/dunstable_article_signalling_station_two.htm',
    ),
  ],
);
