/// Hitzeindex: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const heatIndexDefinition = ToolDefinition(
  id: 'heatindex',
  aliases: [ToolAlias('HeatIndex_heatindex')],
  titleKey: 'tool.heatindex',
  descriptionKey: 'heatindex.description',
  exampleKey: 'heatindex.example',
  category: 'science',
  groups: ['group.weather'],
  body: FormBody([
    temperatureField,
    temperatureUnitField,
    humidityField,
    outputTemperatureUnitField,
  ]),
  keywords: ['heatindex.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Hitzeindex',
      sourceUrl: 'https://de.wikipedia.org/w/index.php?title=Hitzeindex&oldid=243515966',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
