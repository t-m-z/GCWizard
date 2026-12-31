/// Wettersymbole auf Wetterkarten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const weathersymbolsDefinition = ToolDefinition(
  id: 'weathersymbols',
  aliases: [ToolAlias('WeatherSymbols_weathersymbols')],
  titleKey: 'tool.weathersymbols',
  descriptionKey: 'weathersymbols.description',
  category: 'science',
  groups: ['group.weather'],
  body: FormBody([
    FieldSpec(
      'show',
      'weathersymbols.show',
      ChoiceFieldKind([
        Choice('ww', 'weathersymbols.show_ww'),
        Choice('w', 'weathersymbols.show_w'),
        Choice('a', 'weathersymbols.show_a'),
        Choice('n', 'weathersymbols.show_n'),
        Choice('c', 'weathersymbols.show_c'),
        Choice('cl', 'weathersymbols.show_cl'),
        Choice('cm', 'weathersymbols.show_cm'),
        Choice('ch', 'weathersymbols.show_ch'),
      ]),
      defaultValue: 'ww',
    ),
  ]),
  keywords: ['weathersymbols.keywords'],
  licenses: [
    ToolLicenseImage(
      author: 'Unknown',
      title: 'WEATHER FIGURES AND SYMBOLS',
      sourceUrl: 'https://web.archive.org/web/20230809231644/https://cdn2.hubspot.net/hubfs/604407/weather_symbols.gif',
      licenseType: ToolLicenseType.publicDomain,
      useType: ToolLicenseUseType.copy,
    ),
    ToolLicenseImage(
      author: 'Unknown',
      title: 'Past Weather',
      sourceUrl: 'https://web.archive.org/web/20231123172913/https://www.wpc.ncep.noaa.gov/dailywxmap/plottedwx.html',
      licenseType: ToolLicenseType.publicDomain,
      useType: ToolLicenseUseType.copy,
    ),
    ToolLicenseImage(
      author: 'Unknown',
      title: 'Pressure Tendency',
      sourceUrl: 'https://web.archive.org/web/20231123172913/https://www.wpc.ncep.noaa.gov/dailywxmap/plottedwx.html',
      licenseType: ToolLicenseType.publicDomain,
      useType: ToolLicenseUseType.copy,
    ),
    ToolLicenseImage(
      author: 'Unknown',
      title: 'Sky Cover',
      sourceUrl: 'https://web.archive.org/web/20231123172913/https://www.wpc.ncep.noaa.gov/dailywxmap/plottedwx.html',
      licenseType: ToolLicenseType.publicDomain,
      useType: ToolLicenseUseType.copy,
    ),
    ToolLicenseImage(
      author: 'Unknown',
      title: 'Low Clouds',
      sourceUrl: 'https://web.archive.org/web/20231123172913/https://www.wpc.ncep.noaa.gov/dailywxmap/plottedwx.html',
      licenseType: ToolLicenseType.publicDomain,
      useType: ToolLicenseUseType.copy,
    ),
    ToolLicenseImage(
      author: 'Unknown',
      title: 'Middle Clouds',
      sourceUrl: 'https://web.archive.org/web/20231123172913/https://www.wpc.ncep.noaa.gov/dailywxmap/plottedwx.html',
      licenseType: ToolLicenseType.publicDomain,
      useType: ToolLicenseUseType.copy,
    ),
    ToolLicenseImage(
      author: 'Unknown',
      title: 'High Clouds',
      sourceUrl: 'https://web.archive.org/web/20231123172913/https://www.wpc.ncep.noaa.gov/dailywxmap/plottedwx.html',
      licenseType: ToolLicenseType.publicDomain,
      useType: ToolLicenseUseType.copy,
    ),
  ],
);
