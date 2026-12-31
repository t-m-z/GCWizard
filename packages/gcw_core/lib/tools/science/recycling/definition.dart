/// Recycling-Codes: Metadaten.
library;

import '../../../src/tool.dart';

const recyclingDefinition = ToolDefinition(
  id: 'recycling',
  aliases: [ToolAlias('Recycling_recycling')],
  titleKey: 'tool.recycling',
  descriptionKey: 'recycling.description',
  exampleKey: 'recycling.example',
  category: 'science',
  body: FormBody([]),
  keywords: ['recycling.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Bundesministerium der Justiz',
      title: 'Verpackungsgesetz, Anlage 5',
      sourceUrl: 'http://www.gesetze-im-internet.de/verpackg/anlage_5.html',
    ),
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Recycling-Code',
      sourceUrl: 'https://de.wikipedia.org/wiki/Recycling-Code',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
