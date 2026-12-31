/// Beginn der Jahreszeiten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const astronomySeasonsDefinition = ToolDefinition(
  id: 'astronomy_seasons',
  aliases: [ToolAlias('Seasons_astronomy_seasons')],
  titleKey: 'tool.astronomy_seasons',
  descriptionKey: 'astronomy_seasons.description',
  category: 'science',
  groups: ['group.astronomy'],
  body: FormBody([
    FieldSpec(
      'year',
      'dates.year',
      IntegerFieldKind(min: -1000, max: 3000),
      defaultValue: 2026,
    ),
    timeZoneField,
  ]),
  keywords: ['astronomy_seasons.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Don Cross (@cosinekitty)',
      title: 'Astronomy Engine',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20260426004116/https://github.com/cosinekitty/astronomy/blob/master/LICENSE',
      sourceUrl: 'https://web.archive.org/web/20260426004116/https://github.com/cosinekitty/astronomy/',
    ),
  ],
);
