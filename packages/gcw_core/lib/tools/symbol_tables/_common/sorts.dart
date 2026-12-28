/// Sonderreihenfolgen einiger Symboltabellen (`sortHook`, BODY-010).
///
/// Die `hooks.dart` der betroffenen Tabellen nutzt sie, sobald die Tabellen in
/// den Neubau kommen.
library;

import '../../../src/symbols.dart';

/// Notennamen, Dateiname `<nummer>_<vorzeichen>`: nach Vorzeichen, dann Nummer.
List<SymbolEntry> sortNoteNames(List<SymbolEntry> entries) => _sorted(
  entries,
  (e) {
    final parts = e.name.split('_');
    return (int.tryParse(parts[0]), parts.length > 1 ? parts[1] : '');
  },
  (a, b) {
    final sign = a.$2.compareTo(b.$2);
    return sign != 0 ? sign : _compareKnown(a.$1, b.$1);
  },
);

/// Notenwerte, Dateiname `<punkte>_<wert>`: erst ohne Punkt, dann große Werte.
List<SymbolEntry> sortNoteValues(List<SymbolEntry> entries) => _sorted(
  entries,
  (e) {
    final parts = e.name.replaceAll(RegExp(r'^_*|_*$'), '').split('_');
    return (int.tryParse(parts[0]), int.tryParse(parts[1]));
  },
  (a, b) {
    if (a.$1 == null || b.$1 == null) return 0;
    final dots = a.$1!.compareTo(b.$1!);
    return dots != 0 ? dots : _compareKnown(b.$2, a.$2);
  },
);

/// Deutsche Verkehrszeichen, Code `<nummer>.<unter>-<variante>`.
List<SymbolEntry> sortGermanTrafficSigns(List<SymbolEntry> entries) => _sorted(
  entries,
  (e) {
    final dash = e.code.split('-');
    final dot = dash[0].split('.');
    return [
      int.tryParse(dot[0]),
      dot.length > 1 ? int.tryParse(dot[1]) : 0,
      dash.length > 1 ? int.tryParse(dash[1]) : 0,
    ];
  },
  (a, b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] == null || b[i] == null) return 0;
      final order = a[i]!.compareTo(b[i]!);
      if (order != 0) return order;
    }
    return 0;
  },
);

int _compareKnown(int? a, int? b) =>
    a == null || b == null ? 0 : a.compareTo(b);

List<SymbolEntry> _sorted<K>(
  List<SymbolEntry> entries,
  K Function(SymbolEntry entry) key,
  int Function(K a, K b) compare,
) => ([
  for (final e in entries) (key(e), e),
]..sort((a, b) => compare(a.$1, b.$1))).map((e) => e.$2).toList();
