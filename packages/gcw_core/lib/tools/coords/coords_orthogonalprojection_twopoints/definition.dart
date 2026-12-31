/// Lot auf eine Linie durch zwei Punkte: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsOrthogonalprojectionTwopointsDefinition = ToolDefinition(
  id: 'coords_orthogonalprojection_twopoints',
  aliases: [
    ToolAlias(
      'OrthogonalProjectionTwoPoints_coords_orthogonalprojection_twopoints',
    ),
  ],
  titleKey: 'tool.coords_orthogonalprojection_twopoints',
  descriptionKey: 'coords_orthogonalprojection_twopoints.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec(
      'point',
      'coords_orthogonalprojection_twopoints.point',
      CoordinateFieldKind(),
    ),
    FieldSpec(
      'start',
      'coords_orthogonalprojection_twopoints.start',
      CoordinateFieldKind(),
    ),
    FieldSpec(
      'end',
      'coords_orthogonalprojection_twopoints.end',
      CoordinateFieldKind(),
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_orthogonalprojection_twopoints.keywords'],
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
