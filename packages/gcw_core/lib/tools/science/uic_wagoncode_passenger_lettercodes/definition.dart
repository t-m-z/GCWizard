/// Buchstaben der Reisezugwagen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const uicWagoncodePassengerLettercodesDefinition = ToolDefinition(
  id: 'uic_wagoncode_passenger_lettercodes',
  aliases: [
    ToolAlias(
      'UICWagonCodePassengerLettercodes_uic_wagoncode_passenger_lettercodes',
    ),
  ],
  titleKey: 'tool.uic_wagoncode_passenger_lettercodes',
  descriptionKey: 'uic_wagoncode_passenger_lettercodes.description',
  exampleKey: 'uic_wagoncode_passenger_lettercodes.example',
  category: 'science',
  groups: ['group.uic'],
  body: FormBody([
    FieldSpec(
      'country',
      'uic.country',
      ChoiceFieldKind([
        Choice('80', 'uic_wagoncode_passenger_lettercodes.country_80'),
        Choice('50', 'uic_wagoncode_passenger_lettercodes.country_50'),
        Choice('81', 'uic_wagoncode_passenger_lettercodes.country_81'),
        Choice('85', 'uic_wagoncode_passenger_lettercodes.country_85'),
        Choice('74', 'uic_wagoncode_passenger_lettercodes.country_74'),
        Choice('76', 'uic_wagoncode_passenger_lettercodes.country_76'),
        Choice('other', 'uic_wagoncode_passenger_lettercodes.country_other'),
      ]),
      defaultValue: '80',
    ),
    FieldSpec(
      'letters',
      'uic_wagoncode_passenger_lettercodes.letters',
      TextFieldKind(),
    ),
  ]),
  keywords: ['uic_wagoncode_passenger_lettercodes.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: '*.wikipedia.org and contributors',
      title: 'UIC Wagennummer',
      sourceUrl: 'https://de.wikipedia.org/w/index.php?title=UIC-Wagennummer&oldid=247540929',
      licenseType: ToolLicenseType.ccBySa4,
      licenseUrl: 'https://web.archive.org/web/20240718115628/https://creativecommons.org/licenses/by-sa/4.0/deed.de',
      customComment: 'incl. linked pages and different languages',
    ),
    ToolLicenseOfflineArticle(
      author: 'UIC - Union Internationale des Chemins de fer',
      title: 'UIC 438-X',
    ),
    ToolLicenseOnlineArticle(
      author: 'Christian Dittmer (deutsche-reisezugwagen.de)',
      title: 'Aufbau der UIC-Wagennummer',
      sourceUrl: 'https://web.archive.org/web/20240819155722/https://www.deutsche-reisezugwagen.de/lexikon/aufbau-der-uic-wagennummer/',
    ),
  ],
);
