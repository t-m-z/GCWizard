/// Auf- und Untergang des Mondes: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const astronomyMoonrisesetDefinition = ToolDefinition(
  id: 'astronomy_moonriseset',
  aliases: [ToolAlias('MoonRiseSet_astronomy_moonriseset')],
  titleKey: 'tool.astronomy_moonriseset',
  descriptionKey: 'astronomy_moonriseset.description',
  category: 'science',
  groups: ['group.astronomy'],
  body: FormBody([
    FieldSpec('location', 'astronomy.location', CoordinateFieldKind()),
    FieldSpec(
      'date',
      'dates.date',
      DateTimeFieldKind(time: false),
      defaultValue: '2026-01-01',
    ),
    timeZoneField,
    ellipsoidField,
  ]),
  keywords: ['astronomy_moonriseset.keywords'],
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
