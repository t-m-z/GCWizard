/// Datensatz einer Symboltabelle (ADR-0025: Daten, keine Logik).
///
/// Im Prototyp liest `flag_lookup` die Einträge aus einer JSON-Datei über den
/// Port `AssetSource`; im Zielbild kommen Bild-ZIP und `config.file` dazu.
library;

import 'dart:convert';

final class SymbolEntry {
  final String code;
  final String name;

  /// Optionale Bild-Referenz: **relativer** Asset-Pfad, wie `tablePath`
  /// relativ zur Wurzel von `gcw_core` (BODY-013). Nur Daten: der Kern lädt
  /// und zeichnet nichts (kein `dart:ui`); die UI-Schicht löst den Pfad auf.
  final String? image;

  const SymbolEntry(this.code, this.name, {this.image});

  /// Liest einen Eintrag aus JSON. `null`, wenn ein Pflichtfeld fehlt – der
  /// Aufrufer entscheidet, ob das ein Fehler ist. Ein unsicherer
  /// `image`-Pfad (siehe [isRelativeAssetPath]) wird zu „kein Bild“.
  static SymbolEntry? fromJson(Map<String, Object?> json) {
    final code = json['code'];
    final name = json['name'];
    if (code is! String || name is! String) return null;
    final image = json['image'];
    return SymbolEntry(
      code,
      name,
      image: image is String && isRelativeAssetPath(image) ? image : null,
    );
  }
}

/// Ist [path] ein relativer Asset-Pfad? Nicht erlaubt: leer, absolut (`/`,
/// `\`), mit Schema (`http:`), mit `..`-Segment. Schützt vor Pfaden, die aus
/// dem Tool-Ordner hinausführen (BODY-013).
bool isRelativeAssetPath(String path) {
  if (path.isEmpty || path.startsWith('/') || path.startsWith(r'\')) {
    return false;
  }
  if (path.contains(':') || path.contains(r'\')) return false;
  return !path.split('/').any((s) => s == '..' || s.isEmpty);
}

/// Sonderreihenfolge einer Symboltabelle (`sortHook`, ADR-0047 Nr. 6b).
typedef SymbolSortHook = List<SymbolEntry> Function(List<SymbolEntry> entries);

/// Sonderverschlüsselung (`encodeHook`, ADR-0047 Nr. 6a): macht aus dem Text
/// eine Folge von Einträgen. Reine Funktion, kein Widget; die App zeichnet die
/// Folge. Unbekannte Teile werden ausgelassen.
typedef SymbolEncodeHook = List<SymbolEntry> Function(
  String text,
  List<SymbolEntry> table,
);

/// Die benannten Haken einer Symboltabelle. Beide sind optional; ohne Haken
/// gilt die Standardlogik (`sortSymbols`, `encodeSymbols`).
final class SymbolTableHooks {
  final SymbolSortHook? sortHook;
  final SymbolEncodeHook? encodeHook;
  const SymbolTableHooks({this.sortHook, this.encodeHook});
}

/// Ein Tool mit Symboltabellen-Haken (`SymbolTableBody`). Eine schmale
/// Schnittstelle statt eines Feldes in jedem `Tool` (ISP).
abstract interface class HasSymbolHooks {
  SymbolTableHooks get symbolHooks;
}

/// Ein Tool, dessen Symbole zu etwas anderem gehören als dem Text im Feld.
abstract interface class HasSymbolText {
  /// Der Text, dessen Symbole zu sehen sind; `null`: der Text im Feld, und die
  /// Symbole lassen sich antippen. [values] sind die Rohwerte des Formulars.
  String? symbolText(Map<String, Object?> values);
}

/// Liest eine Tabelle aus JSON (`[{"code":…, "name":…}]`). Kaputte Einträge
/// fehlen; kaputtes JSON wirft `FormatException` (der Aufrufer entscheidet).
List<SymbolEntry> parseSymbolTable(String json) {
  final decoded = jsonDecode(json);
  if (decoded is! List) throw const FormatException('symbol table: no list');
  return [
    for (final item in decoded.whereType<Map<String, Object?>>())
      ?SymbolEntry.fromJson(item),
  ];
}

bool _caseSensitive(Map<String, Object?> config) =>
    config['case_sensitive'] == true;

/// Standard: nach Code; mit `sortHook` die Reihenfolge des Tools.
List<SymbolEntry> sortSymbols(
  List<SymbolEntry> entries,
  Map<String, Object?> config, {
  SymbolTableHooks? hooks,
}) {
  final hook = hooks?.sortHook;
  if (hook != null) return hook(entries);
  final fold = _caseSensitive(config);
  return [...entries]..sort(
    (a, b) => (fold ? a.code : a.code.toLowerCase()).compareTo(
      fold ? b.code : b.code.toLowerCase(),
    ),
  );
}

/// Standard: jedes Zeichen ist ein Code; `config['ignore']` überspringt
/// Zeichen. Mit `encodeHook` gilt die Logik des Tools.
List<SymbolEntry> encodeSymbols(
  String text,
  List<SymbolEntry> table,
  Map<String, Object?> config, {
  SymbolTableHooks? hooks,
}) {
  final hook = hooks?.encodeHook;
  if (hook != null) return hook(text, table);
  final sensitive = _caseSensitive(config);
  final ignore = config['ignore'] is String ? config['ignore']! as String : '';
  String norm(String s) => sensitive ? s : s.toLowerCase();
  final byCode = {for (final e in table) norm(e.code): e};
  return [
    for (final rune in text.runes)
      if (!ignore.contains(String.fromCharCode(rune)))
        ?byCode[norm(String.fromCharCode(rune))],
  ];
}
