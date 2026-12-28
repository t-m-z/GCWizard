/// Symboltabelle aus Bilddateien (ADR-0025, ADR-0047 Nr. 6, BODY-009/010).
///
/// Eine Tabelle ist ein Ordner mit Bildern; der Dateiname bestimmt, wofür ein
/// Symbol steht. Hier wird aus Dateinamen und `config.file` die sortierte
/// Tabelle. Reine Funktionen: Dateien lädt der Aufrufer, Texte liefert er als
/// Funktion.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'assets.dart';
import 'common_symbols.dart';
import 'symbols.dart';
import 'tool.dart';

/// Inhalt von `config.file`. Jeder Schlüssel darf fehlen; ein Wert vom falschen
/// Typ zählt als nicht gesetzt.
final class SymbolTableConfig {
  /// Schlüssel: `case_sensitive`. Sonst werden alle Codes groß geschrieben.
  final bool caseSensitive;

  /// Schlüssel: `keep_case`. Dateinamen, deren Code trotzdem so bleibt.
  final Set<String> keepCase;

  /// Schlüssel: `ignore`. Codes, die nicht zur Tabelle gehören.
  final Set<String> ignore;

  /// Schlüssel: `translate`. Dateinamen, deren Code ein übersetzter Text ist.
  final Set<String> translate;

  /// Schlüssel: `translation_prefix`. Leer: `symboltables_<tabelle>_`.
  final String translationPrefix;

  /// Schlüssel: `special_mappings`. Code → Ersatz, nur für diese Tabelle.
  final Map<String, String> specialMappings;

  const SymbolTableConfig({
    this.caseSensitive = false,
    this.keepCase = const {},
    this.ignore = const {},
    this.translate = const {},
    this.translationPrefix = '',
    this.specialMappings = const {},
  });

  /// Liest `config.file`. Kaputtes JSON wirft `FormatException`.
  factory SymbolTableConfig.parse(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('symbol table config: no object');
    }
    return SymbolTableConfig.fromMap(decoded);
  }

  factory SymbolTableConfig.fromMap(Map<String, Object?> map) {
    Set<String> strings(String key) => switch (map[key]) {
      final List<Object?> list => {...list.whereType<String>()},
      _ => const {},
    };
    final prefix = map['translation_prefix'];
    final mappings = map['special_mappings'];
    return SymbolTableConfig(
      caseSensitive: map['case_sensitive'] == true,
      keepCase: strings('keep_case'),
      ignore: strings('ignore'),
      translate: strings('translate'),
      translationPrefix: prefix is String ? prefix : '',
      specialMappings: {
        if (mappings is Map<String, Object?>)
          for (final MapEntry(:key, :value) in mappings.entries)
            if (value is String) key: value,
      },
    );
  }

  /// Textschlüssel zu einem Dateinamen aus [translate].
  String textKey(String tableKey, String name) => translationPrefix.isEmpty
      ? 'symboltables_${tableKey}_$name'
      : '$translationPrefix$name';
}

final _imageSuffix = RegExp(r'\.(png|jpg|bmp|gif)$', caseSensitive: false);
final _edgeUnderscores = RegExp(r'^_*|_*$');

/// Liest ein Bild-ZIP: Dateiname → Bilddaten, in der Reihenfolge des ZIPs.
/// Andere Dateien darin (Quellenangaben) fehlen. Enthält [zip] kein Bild, wirft
/// der Aufruf `FormatException`: Dann ist die Datei kaputt oder die falsche.
Map<String, Uint8List> readSymbolImages(Uint8List zip) {
  final images = {
    for (final file in ZipDecoder().decodeBytes(zip))
      if (file.isFile && _imageSuffix.hasMatch(file.name))
        file.name: file.content,
  };
  if (images.isEmpty) throw const FormatException('symbol table: no images');
  return images;
}

/// Baut die sortierte Tabelle aus den Dateinamen eines Bild-ZIPs.
///
/// `SymbolEntry.code` ist der Text, für den das Symbol steht, `name` der
/// Dateiname ohne Endung, `image` der Dateiname. Was kein Bild ist, fehlt.
/// [text] liefert den Text zu einem Schlüssel in der Sprache des Nutzers.
List<SymbolEntry> buildSymbolTable({
  required String tableKey,
  required Iterable<String> files,
  required SymbolTableConfig config,
  required String Function(String key) text,
  SymbolSortHook? sortHook,
}) {
  final translated = <String>{};
  final entries = <SymbolEntry>[];
  for (final file in files) {
    if (!_imageSuffix.hasMatch(file)) continue;
    final name = file.replaceFirst(_imageSuffix, '');
    // Unterstriche am Rand unterscheiden nur Dateien mit demselben Code.
    final base = name.replaceAll(_edgeUnderscores, '');
    final common = commonSymbols[base];
    final isText = common == null && config.translate.contains(base);
    var code = common ?? (isText ? text(config.textKey(tableKey, base)) : base);
    code = config.specialMappings[code] ?? code;
    if (!config.caseSensitive && !config.keepCase.contains(base)) {
      code = code.toUpperCase();
    }
    if (isText) translated.add(code);
    if (config.ignore.contains(code)) continue;
    entries.add(SymbolEntry(code, name, image: file));
  }
  if (sortHook != null) return sortHook(entries);
  return entries..sort((a, b) => _compare(a.code, b.code, translated));
}

/// Zahlen nach Wert, dann Zeichen, dann übersetzte Wörter.
int _compare(String a, String b, Set<String> translated) {
  final intA = int.tryParse(a);
  final intB = int.tryParse(b);
  if (intA != null && intB != null) return intA.compareTo(intB);
  if (intA != null) return -1;
  if (intB != null) return 1;
  final textA = translated.contains(a);
  if (textA != translated.contains(b)) return textA ? 1 : -1;
  return a.compareTo(b);
}

/// Übersetzt [text] in Symbole: an jeder Stelle gilt der längste passende Code.
/// Ohne [caseSensitive] zählt ersatzweise der groß geschriebene Text. `null`
/// steht für ein Zeichen, zu dem es kein Symbol gibt.
List<SymbolEntry?> matchSymbols(
  String text,
  List<SymbolEntry> table, {
  required bool caseSensitive,
}) {
  final byCode = <String, SymbolEntry>{};
  var longest = 0;
  for (final entry in table) {
    byCode.putIfAbsent(entry.code, () => entry);
    if (entry.code.length > longest) longest = entry.code.length;
  }
  final result = <SymbolEntry?>[];
  var start = 0;
  while (start < text.length) {
    SymbolEntry? found;
    var length = text.length - start;
    if (length > longest) length = longest;
    for (; length > 0; length--) {
      final part = text.substring(start, start + length);
      found = byCode[part];
      if (found == null && !caseSensitive) found = byCode[part.toUpperCase()];
      if (found != null) break;
    }
    result.add(found);
    start += found == null ? 1 : length;
  }
  return result;
}

/// Eine geladene Tabelle: Einträge in Anzeigereihenfolge und ihre Bilder.
final class SymbolTable {
  final List<SymbolEntry> entries;

  /// `SymbolEntry.image` → Bilddaten. Leer bei einer Tabelle ohne Bilder.
  final Map<String, Uint8List> images;

  final SymbolTableBody _body;
  final SymbolTableHooks? _hooks;

  const SymbolTable._(this.entries, this.images, this._body, this._hooks);

  /// Lädt die Tabelle von [body]. [tableKey] ist der Ordnername, [text]
  /// liefert übersetzte Codes. Fehlt die Datei oder ist sie kaputt, wirft der
  /// Aufruf; die Oberfläche entscheidet, was sie dann zeigt.
  static Future<SymbolTable> load(
    SymbolTableBody body,
    AssetSource assets, {
    required String tableKey,
    required String Function(String key) text,
    SymbolTableHooks? hooks,
  }) async {
    if (!body.tablePath.endsWith('.zip')) {
      final json = await assets.loadString(body.tablePath);
      final entries = sortSymbols(
        parseSymbolTable(json),
        body.config,
        hooks: hooks,
      );
      return SymbolTable._(entries, const {}, body, hooks);
    }
    final images = readSymbolImages(await assets.loadBytes(body.tablePath));
    final entries = buildSymbolTable(
      tableKey: tableKey,
      files: images.keys,
      config: SymbolTableConfig.fromMap(body.config),
      text: text,
      sortHook: hooks?.sortHook,
    );
    return SymbolTable._(entries, images, body, hooks);
  }

  /// Die Symbole zu [text]. Bei Bildern steht `null` für ein Zeichen ohne
  /// Symbol; Tabellen ohne Bilder und Haken lassen es aus.
  List<SymbolEntry?> encode(String text) =>
      images.isEmpty || _hooks?.encodeHook != null
      ? encodeSymbols(text, entries, _body.config, hooks: _hooks)
      : matchSymbols(
          text,
          entries,
          caseSensitive: SymbolTableConfig.fromMap(_body.config).caseSensitive,
        );
}
