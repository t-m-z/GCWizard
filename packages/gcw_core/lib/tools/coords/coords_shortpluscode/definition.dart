/// Kurze Plus Codes: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsShortpluscodeDefinition = ToolDefinition(
  id: 'coords_shortpluscode',
  titleKey: 'tool.coords_shortpluscode',
  descriptionKey: 'coords_shortpluscode.description',
  exampleKey: 'coords_shortpluscode.example',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('code', 'coords_shortpluscode.code', TextFieldKind()),
    FieldSpec('near', 'coords_shortpluscode.near', CoordinateFieldKind()),
    ellipsoidField,
  ]),
  keywords: ['coords_shortpluscode.keywords'],
  groups: ['group.coordinates'],
  licenses: [
    ToolLicensePortedCode(
      author: '@Google',
      title: 'Open Location Code',
      licenseType: ToolLicenseType.apache2,
      licenseUrl: 'https://web.archive.org/web/20250116091702/https://github.com/google/open-location-code/blob/main/LICENSE',
      sourceUrl: 'https://web.archive.org/web/20250524075014/https://github.com/google/open-location-code',
    ),
  ],
);
