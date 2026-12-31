/// Windchill: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const windchillDefinition = ToolDefinition(
  id: 'windchill',
  aliases: [ToolAlias('Windchill_windchill')],
  titleKey: 'tool.windchill',
  descriptionKey: 'windchill.description',
  exampleKey: 'windchill.example',
  category: 'science',
  groups: ['group.weather'],
  body: FormBody([
    FieldSpec(
      'temperature',
      'weather.temperature',
      DecimalFieldKind(),
      defaultValue: 5.0,
    ),
    temperatureUnitField,
    FieldSpec(
      'wind_speed',
      'weather.wind_speed',
      DecimalFieldKind(),
      defaultValue: 20.0,
    ),
    FieldSpec(
      'wind_unit',
      'weather.wind_unit',
      UnitFieldKind(category: 'velocity'),
      defaultValue: 'kilometers_per_hour',
    ),
    outputTemperatureUnitField,
  ]),
  keywords: ['windchill.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Windchill',
      sourceUrl: 'https://de.wikipedia.org/w/index.php?title=Windchill&oldid=243515968',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
