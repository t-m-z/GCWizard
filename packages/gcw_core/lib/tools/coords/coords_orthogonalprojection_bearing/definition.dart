/// Lot auf eine Linie aus Startpunkt und Peilung: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsOrthogonalprojectionBearingDefinition = ToolDefinition(
  id: 'coords_orthogonalprojection_bearing',
  aliases: [
    ToolAlias(
      'OrthogonalProjectionBearing_coords_orthogonalprojection_bearing',
    ),
  ],
  titleKey: 'tool.coords_orthogonalprojection_bearing',
  descriptionKey: 'coords_orthogonalprojection_bearing.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec(
      'point',
      'coords_orthogonalprojection_bearing.point',
      CoordinateFieldKind(),
    ),
    FieldSpec(
      'start',
      'coords_orthogonalprojection_bearing.start',
      CoordinateFieldKind(),
    ),
    FieldSpec(
      'bearing',
      'coords_orthogonalprojection_bearing.bearing',
      DecimalFieldKind(compass: true),
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_orthogonalprojection_bearing.keywords'],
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
