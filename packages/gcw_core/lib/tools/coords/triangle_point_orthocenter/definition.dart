/// Höhenschnittpunkt eines Dreiecks aus Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const trianglePointOrthocenterDefinition = ToolDefinition(
  id: 'triangle_point_orthocenter',
  aliases: [
    ToolAlias('EllipsoidTriangleOrthocenter_triangle_point_orthocenter'),
  ],
  titleKey: 'tool.triangle_point_orthocenter',
  descriptionKey: 'triangle_point_orthocenter.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  groups: ['group.triangles'],
  body: FormBody([
    FieldSpec('a', 'triangle.a', CoordinateFieldKind()),
    FieldSpec('b', 'triangle.b', CoordinateFieldKind()),
    FieldSpec('c', 'triangle.c', CoordinateFieldKind()),
    ellipsoidField,
  ]),
  keywords: ['triangle_point_orthocenter.keywords'],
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
