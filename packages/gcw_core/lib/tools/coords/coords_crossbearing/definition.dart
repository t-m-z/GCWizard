/// Eigener Standort aus den Peilungen zu zwei bekannten Punkten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsCrossbearingDefinition = ToolDefinition(
  id: 'coords_crossbearing',
  aliases: [ToolAlias('CrossBearing_coords_crossbearing')],
  titleKey: 'tool.coords_crossbearing',
  descriptionKey: 'coords_crossbearing.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_crossbearing.a', CoordinateFieldKind()),
    FieldSpec(
      'bearing_a',
      'coords_crossbearing.bearing_a',
      DecimalFieldKind(compass: true),
    ),
    FieldSpec('b', 'coords_crossbearing.b', CoordinateFieldKind()),
    FieldSpec(
      'bearing_b',
      'coords_crossbearing.bearing_b',
      DecimalFieldKind(compass: true),
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_crossbearing.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Charles Karney',
      title: 'GeographicLib',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250404015636/https://github.com/geographiclib/geographiclib/blob/main/LICENSE.txt',
      sourceUrl: 'https://web.archive.org/web/20250510161411/https://github.com/geographiclib/geographiclib/',
    ),
  ],
);
