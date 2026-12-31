/// Seitenmitten eines Dreiecks aus Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const trianglePointSidesmidpointDefinition = ToolDefinition(
  id: 'triangle_point_sidesmidpoint',
  aliases: [ToolAlias('EllipsoidTriangleMedians_triangle_point_sidesmidpoint')],
  titleKey: 'tool.triangle_point_sidesmidpoint',
  descriptionKey: 'triangle_point_sidesmidpoint.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  groups: ['group.triangles'],
  body: FormBody([
    FieldSpec('a', 'triangle.a', CoordinateFieldKind()),
    FieldSpec('b', 'triangle.b', CoordinateFieldKind()),
    FieldSpec('c', 'triangle.c', CoordinateFieldKind()),
    ellipsoidField,
  ]),
  keywords: ['triangle_point_sidesmidpoint.keywords'],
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
