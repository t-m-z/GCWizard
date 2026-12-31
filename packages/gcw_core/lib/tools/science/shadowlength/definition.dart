/// Länge und Richtung eines Schattens: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const shadowlengthDefinition = ToolDefinition(
  id: 'shadowlength',
  aliases: [ToolAlias('ShadowLength_shadowlength')],
  titleKey: 'tool.shadowlength',
  descriptionKey: 'shadowlength.description',
  category: 'science',
  opensTools: ['coords_openmap'],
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
    FieldSpec('height', 'shadowlength.height', DecimalFieldKind()),
    FieldSpec(
      'unit',
      'shadowlength.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['shadowlength.keywords'],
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
