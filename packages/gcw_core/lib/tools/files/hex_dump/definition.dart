/// Hex-Dump: Metadaten. Eine Datei Byte für Byte (ADR-0052).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

/// Obergrenze der Eingabe (TOOL-056): 25 MiB. Größere Dateien lehnt der Kern ab,
/// bevor das Tool läuft (`error_file_too_large`, Server 413).
const hexDumpMaxBytes = 26214400;

const hexDumpDefinition = ToolDefinition(
  id: 'hex_dump',
  aliases: [ToolAlias('hexviewer'), ToolAlias('HexViewer_hexviewer')],
  titleKey: 'tool.hex_dump',
  descriptionKey: 'hex_dump.description',
  exampleKey: 'hex_dump.example',
  category: 'files',
  // Kein Filter: Ein Hex-Dump zeigt jede Datei.
  body: FormBody([
    FieldSpec(
      'file',
      'hex_dump.file',
      FileFieldKind(maxBytes: hexDumpMaxBytes),
    ),
    FieldSpec(
      'view',
      'hex_dump.view',
      ChoiceFieldKind([
        Choice('dump', 'hex_dump.view_dump'),
        Choice('hex', 'hex_dump.view_hex'),
        Choice('text', 'hex_dump.view_text'),
      ]),
      defaultValue: 'dump',
    ),
    FieldSpec(
      'start',
      'hex_dump.start',
      IntegerFieldKind(min: 0, max: hexDumpMaxBytes),
      defaultValue: 0,
    ),
    FieldSpec(
      'lines',
      'hex_dump.lines',
      IntegerFieldKind(min: 1, max: 4096),
      defaultValue: 64,
    ),
    FieldSpec(
      'width',
      'hex_dump.width',
      IntegerFieldKind(min: 1, max: 32),
      defaultValue: 16,
    ),
  ]),
  keywords: ['hex_dump.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
);
