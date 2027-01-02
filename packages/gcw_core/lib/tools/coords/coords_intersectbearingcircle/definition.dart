/// Schnittpunkte einer Linie mit einem Kreis: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsIntersectbearingcircleDefinition = ToolDefinition(
  id: 'coords_intersectbearingcircle',
  aliases: [
    ToolAlias('IntersectGeodeticAndCircle_coords_intersectbearingcircle'),
  ],
  titleKey: 'tool.coords_intersectbearingcircle',
  descriptionKey: 'coords_intersectbearingcircle.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec(
      'start',
      'coords_intersectbearingcircle.start',
      CoordinateFieldKind(),
    ),
    FieldSpec(
      'bearing',
      'coords_intersectbearingcircle.bearing',
      DecimalFieldKind(compass: true),
    ),
    FieldSpec(
      'center',
      'coords_intersectbearingcircle.center',
      CoordinateFieldKind(),
    ),
    FieldSpec(
      'radius',
      'coords_intersectbearingcircle.radius',
      DecimalFieldKind(),
    ),
    FieldSpec(
      'unit',
      'coords_intersectbearingcircle.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_intersectbearingcircle.keywords'],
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
