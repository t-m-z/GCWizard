/// Feuchtkugeltemperatur: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const wetBulbTemperatureDefinition = ToolDefinition(
  id: 'wet_bulb_temperature',
  aliases: [ToolAlias('WetBulbTemperature_wet_bulb_temperature')],
  titleKey: 'tool.wet_bulb_temperature',
  descriptionKey: 'wet_bulb_temperature.description',
  category: 'science',
  groups: ['group.weather'],
  body: FormBody([
    temperatureField,
    temperatureUnitField,
    humidityField,
    outputTemperatureUnitField,
  ]),
  keywords: ['wet_bulb_temperature.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Wet-bulb globe temperature',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Wet-bulb_globe_temperature&oldid=1237580210',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
