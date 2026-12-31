/// Bauart von Güterwagen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const uicWagoncodeFreightClassificationDefinition = ToolDefinition(
  id: 'uic_wagoncode_freight_classification',
  aliases: [
    ToolAlias(
      'UICWagonCodeFreightClassifications_uic_wagoncode_freight_classification',
    ),
  ],
  titleKey: 'tool.uic_wagoncode_freight_classification',
  descriptionKey: 'uic_wagoncode_freight_classification.description',
  exampleKey: 'uic_wagoncode_freight_classification.example',
  category: 'science',
  groups: ['group.uic'],
  body: FormBody([
    FieldSpec(
      'code',
      'uic_wagoncode_freight_classification.code',
      TextFieldKind(),
    ),
  ]),
  keywords: ['uic_wagoncode_freight_classification.keywords'],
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
  ],
);
