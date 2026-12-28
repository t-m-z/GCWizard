/// Haken der Flaggen-Tabelle (`SymbolTableBody`, ADR-0047 Nr. 6): reine
/// Funktionen, ohne Widgets, nicht in der Definition (TOOL-023).
library;

import '../../../src/symbols.dart';

/// Sonderreihenfolge: nach Ländername statt nach Code.
List<SymbolEntry> sortFlagsByName(List<SymbolEntry> entries) =>
    [...entries]..sort((a, b) => a.name.compareTo(b.name));

/// Sonderverschlüsselung: Flaggen haben zwei Buchstaben. `DEFR` und `DE FR`
/// ergeben die Folge Deutschland, Frankreich. Unbekannte Paare entfallen.
List<SymbolEntry> encodeFlags(String text, List<SymbolEntry> table) {
  final letters = text.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
  final byCode = {for (final e in table) e.code.toUpperCase(): e};
  return [
    for (var i = 0; i + 1 < letters.length; i += 2)
      ?byCode[letters.substring(i, i + 2)],
  ];
}

const flagHooks = SymbolTableHooks(
  sortHook: sortFlagsByName,
  encodeHook: encodeFlags,
);
