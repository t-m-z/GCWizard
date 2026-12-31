/// Schwerpunkt mehrerer Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsCentroidCenterofgravityDefinition = ToolDefinition(
  id: 'coords_centroid_centerofgravity',
  aliases: [
    ToolAlias('CentroidCenterOfGravity_coords_centroid_centerofgravity'),
  ],
  titleKey: 'tool.coords_centroid_centerofgravity',
  descriptionKey: 'coords_centroid_centerofgravity.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec(
      'coordinates',
      'coordinates.lines',
      TextFieldKind(multiline: true),
    ),
    ellipsoidField,
  ]),
  keywords: ['coords_centroid_centerofgravity.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Geo Midpoint (geomidpoint.com)',
      title: 'Calculation Methods: A. Geographic midpoint',
      sourceUrl: 'https://web.archive.org/web/20240606083622/http://www.geomidpoint.com/calculation.html',
    ),
  ],
);
