/// Hex-Dump: Metadaten. Das kleinste Tool mit **Dateieingabe** (ADR-0052).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Obergrenze der Eingabe (TOOL-056): 1 MiB. Größere Dateien lehnt der Kern ab,
/// bevor das Tool läuft (`error_file_too_large`, Server 413).
const hexDumpMaxBytes = 1048576;

const hexDumpDefinition = ToolDefinition(
  id: 'hex_dump',
  titleKey: 'tool.hex_dump',
  category: 'files',
  // Kein Filter: Ein Hex-Dump zeigt jede Datei.
  body: FormBody([
    FieldSpec(
      'file',
      'hex_dump.file',
      FileFieldKind(maxBytes: hexDumpMaxBytes),
    ),
  ]),
  keywords: ['hex_dump.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
);
