/// Humidex: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const humidexDefinition = ToolDefinition(
  id: 'humidex',
  aliases: [ToolAlias('Humidex_humidex')],
  titleKey: 'tool.humidex',
  descriptionKey: 'humidex.description',
  exampleKey: 'humidex.example',
  category: 'science',
  groups: ['group.weather'],
  body: FormBody([
    temperatureField,
    temperatureUnitField,
    humidityField,
    outputTemperatureUnitField,
  ]),
  keywords: ['humidex.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Humidex',
      sourceUrl:
          'https://en.wikipedia.org/w/index.php?title=Humidex&oldid=1235632685',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
