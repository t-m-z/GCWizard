/// Flaggen-Nachschlagen: Logik über einer **Asset**-Tabelle (T6, ARC-025).
///
/// Die Tabelle liegt als JSON **im Tool-Ordner** (`assets/flags.json`, T1/T6)
/// und wird über den Port `AssetSource` geladen: In der App liefert ihn
/// `rootBundle`, im Server das Dateisystem, im Test eine Map. Das Tool weiß
/// nicht, welcher es ist (Dependency Inversion).
///
/// Zwei Fehlerarten werden bewusst unterschieden (Q1):
/// - Tabelle fehlt oder ist kaputt → `error_symbol_asset` (Art `io`, HTTP 502)
/// - Code steht nicht in der Tabelle → `error_symbol_not_found` (Eingabe, 422)
library;

import 'dart:async';
import 'dart:convert';

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/symbols.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'hooks.dart';
import 'model.dart';

// `flagTablePath` steht in der Definition (Daten); hier für bestehende Importe.
export 'definition.dart' show flagTablePath;

const _assetError = AppException('error_symbol_asset', kind: ErrorKind.io);

final class FlagLookupTool extends CalcTool<FlagLookupModel>
    implements HasSymbolHooks {
  const FlagLookupTool();

  @override
  SymbolTableHooks get symbolHooks => flagHooks;

  @override
  ToolDefinition get definition => flagLookupDefinition;

  @override
  FlagLookupModel create(FieldValues values) =>
      FlagLookupModel(values.text('code'));

  @override
  Future<Result<ToolOutput>> run(FlagLookupModel model, RunContext ctx) async {
    final needle = model.code.trim().toUpperCase();
    if (needle.isEmpty) {
      return const Err(
        AppException('error_symbol_missing', fields: {'field': 'code'}),
      );
    }
    final source = ctx.assets;
    if (source == null) return const Err(_assetError);
    final String raw;
    try {
      raw = await source.loadString(flagTablePath);
    } on Object {
      // Bewusst breit: `rootBundle` meldet eine fehlende Datei als
      // `FlutterError` (ein `Error`), das Dateisystem als `FileSystemException`.
      return const Err(_assetError);
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const Err(_assetError);
    }
    if (decoded is! List) return const Err(_assetError);
    for (final item in decoded.whereType<Map<String, Object?>>()) {
      final entry = SymbolEntry.fromJson(item);
      if (entry != null && entry.code == needle) {
        return Ok(TextOutput('${_flagEmoji(needle)} ${entry.name} ($needle)'));
      }
    }
    return const Err(
      AppException('error_symbol_not_found', fields: {'field': 'code'}),
    );
  }

  /// Baut das Flaggen-Emoji aus zwei Buchstaben: „Regional Indicator“-Zeichen
  /// beginnen bei U+1F1E6 (= A); zwei davon nebeneinander ergeben eine Flagge.
  String _flagEmoji(String code) {
    if (code.length != 2) return '';
    return String.fromCharCodes(
      code.codeUnits.map((unit) => 0x1F1E6 + (unit - 0x41)),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(FlagLookupTool());
