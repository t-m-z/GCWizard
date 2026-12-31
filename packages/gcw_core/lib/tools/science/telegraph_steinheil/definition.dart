/// Schreibtelegraf von Carl August von Steinheil (1837): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const steinheilTelegraphDefinition = ToolDefinition(
  id: 'telegraph_steinheil',
  aliases: [ToolAlias('SteinheilTelegraph_telegraph_steinheil')],
  titleKey: 'tool.telegraph_steinheil',
  descriptionKey: 'telegraph_steinheil.description',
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
  keywords: ['telegraph_steinheil.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Steinheilschrift',
      sourceUrl: 'https://de.wikipedia.org/w/index.php?title=Steinheilschrift&oldid=225516165',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineBook(
      author: 'Taliaferro Preston Shaffner',
      title: 'The Telegraph Manual',
      publisher: 'Pudney & Russell',
      year: 1859,
      sourceUrl: 'https://archive.org/details/telegraphmanualc00shafrich/page/n3/mode/2up',
      customComment: 'Chapter XII, Page 178',
    ),
  ],
);
