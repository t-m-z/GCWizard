/// Summer Simmer Index: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const summerSimmerIndexDefinition = ToolDefinition(
  id: 'summersimmerindex',
  aliases: [ToolAlias('SummerSimmerIndex_summersimmerindex')],
  titleKey: 'tool.summersimmerindex',
  descriptionKey: 'summersimmerindex.description',
  exampleKey: 'summersimmerindex.example',
  category: 'science',
  groups: ['group.weather'],
  body: FormBody([
    temperatureField,
    temperatureUnitField,
    humidityField,
    outputTemperatureUnitField,
  ]),
  keywords: ['summersimmerindex.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'John W. Pepi, Maynard, MA',
      title: 'Summer Simmer Index - The NEW SUMMER SIMMER INDEX - A COMFORT INDEX FOR THE NEW MILLENNIUM',
      sourceUrl: 'https://web.archive.org/web/20240910160710/http://summersimmer.com/home.htm',
    ),
    ToolLicenseOnlineArticle(
      author: 'nCalculators',
      title: 'Summer Simmer Index Calculator',
      sourceUrl: 'https://web.archive.org/web/20240910160327/https://ncalculators.com/meteorology/summer-simmer-index-calculator.htm',
    ),
  ],
);
