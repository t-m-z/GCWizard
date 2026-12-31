/// Schnittpunkt zweier Linien durch je zwei Punkte: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsIntersectfourpointsDefinition = ToolDefinition(
  id: 'coords_intersectfourpoints',
  aliases: [ToolAlias('IntersectFourPoints_coords_intersectfourpoints')],
  titleKey: 'tool.coords_intersectfourpoints',
  descriptionKey: 'coords_intersectfourpoints.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('a1', 'coords_intersectfourpoints.a1', CoordinateFieldKind()),
    FieldSpec('a2', 'coords_intersectfourpoints.a2', CoordinateFieldKind()),
    FieldSpec('b1', 'coords_intersectfourpoints.b1', CoordinateFieldKind()),
    FieldSpec('b2', 'coords_intersectfourpoints.b2', CoordinateFieldKind()),
    ellipsoidField,
  ]),
  keywords: ['coords_intersectfourpoints.keywords'],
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
