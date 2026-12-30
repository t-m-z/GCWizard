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

import 'dart:math';

import '../../../domain/files/file_type.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class HexDumpTool extends CalcTool<HexDumpModel> {
  const HexDumpTool();

  @override
  ToolDefinition get definition => hexDumpDefinition;

  @override
  HexDumpModel create(FieldValues values) => HexDumpModel(
    values.file('file'),
    view: values.choice('view'),
    start: values.integer('start'),
    lines: values.integer('lines'),
    width: values.integer('width'),
  );

  @override
  Result<ToolOutput> run(HexDumpModel model, RunContext ctx) {
    final bytes = model.file.bytes;
    if (model.start > 0 && model.start >= bytes.length) {
      return const Err(
        AppException('error_field_range', fields: {'field': 'start'}),
      );
    }
    return Ok(TextOutput(hexDump(model)));
  }
}

String _hex(int byte) => byte.toRadixString(16).padLeft(2, '0');

/// Bytes als Latin-1; Steuerzeichen sind ein Punkt.
String _char(int byte) => byte < 0x20 || byte >= 0x7F && byte < 0xA0
    ? '.'
    : String.fromCharCode(byte);

/// Bei `dump` eine Kopfzeile (`name · n B`), dann je Zeile Adresse, Hex, Text.
String hexDump(HexDumpModel model) {
  final HexDumpModel(:start, :width, :view) = model;
  final bytes = model.file.bytes;
  final end = min(start + model.lines * width, bytes.length);
  if (view == 'text') {
    if (readableText(bytes.sublist(start, end)) case final text?) return text;
    // Zeilenumbrüche der Datei bleiben, sonst ginge der Aufbau verloren.
    return [
      for (final byte in bytes.skip(start).take(end - start))
        byte == 0x0A
            ? '\n'
            : byte == 0x0D
            ? ''
            : _char(byte),
    ].join();
  }
  final lines = <String>[
    if (view == 'dump') '${model.file.name} · ${bytes.length} B',
  ];
  for (var offset = start; offset < end; offset += width) {
    final row = bytes.sublist(offset, min(offset + width, end));
    if (view == 'hex') {
      lines.add(row.map(_hex).join(' ').toUpperCase());
      continue;
    }
    final hex = [for (final byte in row) '${_hex(byte)} '].join();
    lines.add(
      '${offset.toRadixString(16).padLeft(8, '0')}  '
      '${hex.padRight(width * 3)} |${row.map(_char).join()}|',
    );
  }
  if (view == 'dump' && bytes.length > end) {
    lines.add('… +${bytes.length - end} B');
  }
  return lines.join('\n');
}

ToolEntry createEntry() => const ToolEntry(HexDumpTool());
