/// Dritter Punkt aus zwei Punkten und den Winkeln dort: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsIntersectionDefinition = ToolDefinition(
  id: 'coords_intersection',
  aliases: [ToolAlias('Intersection_coords_intersection')],
  titleKey: 'tool.coords_intersection',
  descriptionKey: 'coords_intersection.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a', 'coords_intersection.a', CoordinateFieldKind()),
    FieldSpec('angle_a', 'coords_intersection.angle_a', DecimalFieldKind()),
    FieldSpec('b', 'coords_intersection.b', CoordinateFieldKind()),
    FieldSpec('angle_b', 'coords_intersection.angle_b', DecimalFieldKind()),
    ellipsoidField,
  ]),
  keywords: ['coords_intersection.keywords'],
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
