/// Stand und Phase des Mondes: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const astronomyMoonpositionDefinition = ToolDefinition(
  id: 'astronomy_moonposition',
  aliases: [ToolAlias('MoonPosition_astronomy_moonposition')],
  titleKey: 'tool.astronomy_moonposition',
  descriptionKey: 'astronomy_moonposition.description',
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
  keywords: ['astronomy_moonposition.keywords'],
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
