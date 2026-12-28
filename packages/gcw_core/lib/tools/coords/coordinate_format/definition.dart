/// Koordinatenformat: Metadaten. Das Feld ist ein **Koordinatenfeld**: Der
/// Kern erlaubt dafür zusätzlich die Schlüssel `format` und `subtype`, und die
/// App zeichnet das Koordinaten-Widget mit Formatwahl (UI-023, EXT-022).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordinateFormatDefinition = ToolDefinition(
  id: 'coordinate_format',
  titleKey: 'tool.coordinate_format',
  category: 'coords',
  body: FormBody([
    FieldSpec('input', 'coordinate_format.input', CoordinateFieldKind()),
  ]),
  keywords: [
    'coordinate_format.keywords',
  ], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.coordinates'],
  order: 10,
);
