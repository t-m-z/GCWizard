/// Schnittpunkt zweier Linien aus Startpunkt und Peilung: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsIntersectbearingsDefinition = ToolDefinition(
  id: 'coords_intersectbearings',
  aliases: [ToolAlias('IntersectBearings_coords_intersectbearings')],
  titleKey: 'tool.coords_intersectbearings',
  descriptionKey: 'coords_intersectbearings.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_intersectbearings.a', CoordinateFieldKind()),
    FieldSpec(
      'bearing_a',
      'coords_intersectbearings.bearing_a',
      DecimalFieldKind(compass: true),
    ),
    FieldSpec('b', 'coords_intersectbearings.b', CoordinateFieldKind()),
    FieldSpec(
      'bearing_b',
      'coords_intersectbearings.bearing_b',
      DecimalFieldKind(compass: true),
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_intersectbearings.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Charles Karney',
      title: 'GeographicLib',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250404015636/https://github.com/geographiclib/geographiclib/blob/main/LICENSE.txt',
      sourceUrl: 'https://web.archive.org/web/20250510161411/https://github.com/geographiclib/geographiclib/',
    ),
    ToolLicenseOnlineArticle(
      author: 'S. Baselga, J. C. Martínez-Llario',
      year: 2018,
      title: 'Intersection and point-to-line solutions for geodesics on the ellipsoid',
      sourceUrl: 'https://doi.org/10.1007/s11200-017-1020-z',
    ),
  ],
);
