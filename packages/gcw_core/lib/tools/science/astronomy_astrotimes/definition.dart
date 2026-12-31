/// Astronomische Zeitangaben: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const astronomyAstrotimesDefinition = ToolDefinition(
  id: 'astronomy_astrotimes',
  aliases: [ToolAlias('AstroTimes_astronomy_astrotimes')],
  titleKey: 'tool.astronomy_astrotimes',
  descriptionKey: 'astronomy_astrotimes.description',
  category: 'science',
  groups: ['group.astronomy'],
  body: FormBody([
    FieldSpec('location', 'astronomy.location', CoordinateFieldKind()),
    FieldSpec(
      'date',
      'astronomy.datetime',
      DateTimeFieldKind(),
      defaultValue: '2026-01-01T12:00:00',
    ),
    timeZoneField,
    ellipsoidField,
  ]),
  keywords: ['astronomy_astrotimes.keywords'],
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
