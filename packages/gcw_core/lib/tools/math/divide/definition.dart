/// Division: Metadaten. Das einfachste Rechen-Tool mit Fehlerpfad.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const divideDefinition = ToolDefinition(
  id: 'divide',
  titleKey: 'tool.divide',
  category: 'math',
  // Eigene **Eingabe**-View in der App (`a ÷ b` in einer Zeile, ADR-0047);
  // die Felder bleiben Standard (Tab, Verlauf, Link, Server).
  body: CustomBody(CustomKind.input, [
    // `DecimalFieldKind`: der Kern nimmt `int` und `double` an und liefert `double`.
    FieldSpec('numerator', 'divide.numerator', DecimalFieldKind()),
    FieldSpec('denominator', 'divide.denominator', DecimalFieldKind()),
  ]),
  keywords: ['divide.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.calculators'],
  order: 10,
);
