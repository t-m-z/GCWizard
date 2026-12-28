/// Langsamer Zähler: Metadaten. Ein ganz normales Tool; `runMode: manual` ist
/// nur der Hinweis „bekannt langsam“ (RUN-020): Der Rahmen zeigt gleich einen
/// Berechnen-Knopf, statt live bei jeder Eingabe zu rechnen. Ohne den Hinweis
/// würde die Sitzung nach zwei langsamen Läufen selbst umschalten (RUN-024).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const slowCounterDefinition = ToolDefinition(
  id: 'slow_counter',
  titleKey: 'tool.slow_counter',
  category: 'jobs',
  runMode: RunMode.manual,
  // Eigene **Ausgabe**-View in der App (großer Zähler, ADR-0047); die Ausgabe
  // bleibt eine `NumberOutput` (Server: `type: number`).
  body: CustomBody(CustomKind.output, [
    // Ganzzahl mit Grenzen: 0 und negative Werte sind Eingabefehler.
    FieldSpec('limit', 'slow_counter.limit', IntegerFieldKind(min: 1)),
  ]),
  keywords: ['slow_counter.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
);
