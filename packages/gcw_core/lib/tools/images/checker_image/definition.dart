/// Schachbrett-Bild: Metadaten. Das kleinste Tool mit **Bildausgabe**
/// (ADR-0052). Es braucht keine Bild-Bibliothek: Das PNG entsteht in
/// `png.dart` aus ein paar Zeilen reinem Dart.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const checkerImageDefinition = ToolDefinition(
  id: 'checker_image',
  titleKey: 'tool.checker_image',
  category: 'images',
  body: FormBody([
    FieldSpec(
      'cells',
      'checker_image.cells',
      IntegerFieldKind(min: 1, max: 32),
      defaultValue: 8,
    ),
    FieldSpec(
      'scale',
      'checker_image.scale',
      IntegerFieldKind(min: 1, max: 16),
      defaultValue: 8,
    ),
  ]),
  // Aus dem Bild kann man den Hex-Dump öffnen; die Datei wandert als
  // `AssetRef` mit (NAV-029). Kein Import zwischen den Tool-Ordnern.
  opensTools: ['hex_dump'],
  keywords: ['checker_image.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
);
