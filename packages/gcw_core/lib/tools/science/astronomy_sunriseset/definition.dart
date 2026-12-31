/// Auf- und Untergang der Sonne: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const astronomySunrisesetDefinition = ToolDefinition(
  id: 'astronomy_sunriseset',
  aliases: [ToolAlias('SunRiseSet_astronomy_sunriseset')],
  titleKey: 'tool.astronomy_sunriseset',
  descriptionKey: 'astronomy_sunriseset.description',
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
  keywords: ['astronomy_sunriseset.keywords'],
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
