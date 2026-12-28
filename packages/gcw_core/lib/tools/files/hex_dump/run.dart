/// Hex-Dump: ein `CalcTool` mit einer Datei als Eingabe.
///
/// Für Einsteiger:
/// - `values.file('file')` ist sicher eine `FileValue` mit Name und Bytes. Die
///   Prüfung (Typ, Größe, Filter) hat der Kern schon erledigt (TOOL-055).
/// - Das Tool kennt keinen Dateidialog und keinen Speicher: Woher die Bytes
///   kommen (Auswahl, anderes Tool, REST-Base64), ist dem Tool gleich.
/// - Die Ausgabe ist ein normaler Text mit Kopierwert (`copy`), nicht
///   `BinaryOutput`: Sie hat eine Textform.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// So viele Bytes zeigt der Dump höchstens (64 Zeilen zu 16 Bytes).
const hexDumpShownBytes = 1024;

final class HexDumpTool extends CalcTool<HexDumpModel> {
  const HexDumpTool();

  @override
  ToolDefinition get definition => hexDumpDefinition;

  @override
  HexDumpModel create(FieldValues values) => HexDumpModel(values.file('file'));

  @override
  Result<ToolOutput> run(HexDumpModel model, RunContext ctx) =>
      Ok(TextOutput(hexDump(model)));
}

/// Kopfzeile (`name · n B`), dann je 16 Bytes: Offset, Hex, ASCII.
String hexDump(HexDumpModel model) {
  final bytes = model.file.bytes;
  final shown = bytes.length < hexDumpShownBytes
      ? bytes.length
      : hexDumpShownBytes;
  final lines = <String>['${model.file.name} · ${bytes.length} B'];
  for (var offset = 0; offset < shown; offset += 16) {
    final end = offset + 16 < shown ? offset + 16 : shown;
    final hex = StringBuffer();
    final ascii = StringBuffer();
    for (var i = offset; i < offset + 16; i++) {
      if (i < end) {
        hex.write('${bytes[i].toRadixString(16).padLeft(2, '0')} ');
        ascii.writeCharCode(
          bytes[i] >= 0x20 && bytes[i] < 0x7f ? bytes[i] : 0x2e,
        );
      } else {
        hex.write('   ');
      }
    }
    lines.add('${offset.toRadixString(16).padLeft(8, '0')}  $hex |$ascii|');
  }
  if (bytes.length > shown) lines.add('… +${bytes.length - shown} B');
  return lines.join('\n');
}

ToolEntry createEntry() => const ToolEntry(HexDumpTool());
