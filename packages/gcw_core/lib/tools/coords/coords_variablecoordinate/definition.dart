/// Koordinaten mit Variablen und Formeln: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsVariablecoordinateDefinition = ToolDefinition(
  id: 'coords_variablecoordinate',
  aliases: [ToolAlias('VariableCoordinateFormulas_coords_variablecoordinate')],
  titleKey: 'tool.coords_variablecoordinate',
  descriptionKey: 'coords_variablecoordinate.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  timeLimit: Duration(minutes: 2),
  body: FormBody([
    FieldSpec(
      'coordinate',
      'coords_variablecoordinate.coordinate',
      TextFieldKind(formula: true),
    ),
    FieldSpec(
      'variables',
      'coords_variablecoordinate.variables',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    FieldSpec(
      'padding',
      'coords_variablecoordinate.padding',
      ChoiceFieldKind([
        Choice('right', 'coords_variablecoordinate.padding_right'),
        Choice('left', 'coords_variablecoordinate.padding_left'),
      ]),
      defaultValue: 'right',
    ),
    FieldSpec(
      'bearing',
      'coords_variablecoordinate.bearing',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'distance',
      'coords_variablecoordinate.distance',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'unit',
      'coords_variablecoordinate.unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    FieldSpec(
      'reverse',
      'coords_variablecoordinate.reverse',
      FlagFieldKind(),
      defaultValue: false,
    ),
    ellipsoidField,
  ]),
  savedInputs: SavedInputs([
    'coordinate',
    'variables',
    'padding',
    'bearing',
    'distance',
    'unit',
    'reverse',
  ]),
  keywords: ['coords_variablecoordinate.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Charles Karney',
      title: 'GeographicLib',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250404015636/https://github.com/geographiclib/geographiclib/blob/main/LICENSE.txt',
      sourceUrl: 'https://web.archive.org/web/20250510161411/https://github.com/geographiclib/geographiclib/',
    ),
    // Intervallsuche für „Rückwärts“; die alte App nannte die Quelle nur an
    // anderen Tools.
    ToolLicensePortedCode(
      author: 'Paul Kohut',
      title: 'GeoFormula and TerpsTest',
      licenseType: ToolLicenseType.apache2,
      licenseUrl: 'https://web.archive.org/web/20250630134556/https://github.com/pkohut/GeoFormulas?tab=readme-ov-file#legal-stuff',
      sourceUrl: 'http://web.archive.org/web/20240812021538/https://github.com/pkohut/GeoFormulas',
    ),
  ],
);
