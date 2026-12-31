/// Arithmetisches Mittel mehrerer Koordinaten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsCentroidDefinition = ToolDefinition(
  id: 'coords_centroid',
  aliases: [ToolAlias('CentroidArithmeticMean_coords_centroid')],
  titleKey: 'tool.coords_centroid',
  descriptionKey: 'coords_centroid.description',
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
  keywords: ['coords_centroid.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Geo Midpoint (geomidpoint.com)',
      title: 'Calculation Methods: A. Geographic midpoint',
      sourceUrl: 'https://web.archive.org/web/20240606083622/http://www.geomidpoint.com/calculation.html',
    ),
  ],
);
