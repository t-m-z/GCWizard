/// Fingerabdrücke aller Symboltabellen.
///
/// Fast 15.000 Bilder aus gut 12 MB zu lesen dauert auf dem Handy zu lange,
/// darum rechnet `tool/symbol_prints.dart` sie vorher aus. Nach einer Änderung an
/// einer Symboltabelle muss es noch einmal laufen; `symbol_prints_test.dart`
/// merkt, wenn das fehlt.
library;

import 'dart:convert';
import 'dart:math';

import '../../src/assets.dart';
import 'symbol_print.dart';

const tablePrintsPath = 'lib/domain/symbol_recognition/assets/prints.json';

/// Ein Symbol einer Tabelle: Dateiname ohne Endung und wofür es steht. Bei
/// übersetzten Wörtern ist [code] der Dateiname, denn der Kern kennt die Sprache
/// nicht.
typedef TableSymbol = ({String name, String code, SymbolPrint print});

/// Tabelle (Ordnername) → ihre Symbole.
typedef TablePrints = Map<String, List<TableSymbol>>;

/// Alle Tabellen oder nur [only], wenn es sie gibt. `null`, wenn die Datei
/// fehlt.
Future<TablePrints?> loadTablePrints(
  AssetSource? assets, {
  String? only,
}) async {
  if (assets == null) return null;
  final String text;
  try {
    text = await assets.loadString(tablePrintsPath);
  } on Object {
    // App und Dateisystem melden eine fehlende Datei mit verschiedenen Klassen.
    return null;
  }
  return {
    for (final MapEntry(:key, :value)
        in (jsonDecode(text) as Map<String, Object?>).entries)
      if (only == null || only == key)
        key: [
          for (final symbol in (value! as List<Object?>).skip(1))
            _read(symbol! as List<Object?>),
        ],
  };
}

TableSymbol _read(List<Object?> values) => (
  name: values[0]! as String,
  code: values[1]! as String,
  print: SymbolPrint(values[2]! as String, (values[3]! as num) / 1000),
);

/// Das ähnlichste Symbol aus [table].
({TableSymbol symbol, double similarity})? bestSymbol(
  SymbolPrint print,
  List<TableSymbol> table,
) {
  TableSymbol? best;
  var similarity = 0.0;
  for (final symbol in table) {
    final value = print.similarity(symbol.print);
    if (value > similarity) {
      similarity = value;
      best = symbol;
    }
  }
  return best == null ? null : (symbol: best, similarity: similarity);
}

/// Alle Tabellen mit ihrer mittleren Ähnlichkeit zu [prints], beste zuerst.
List<({String key, double similarity})> rankTables(
  List<SymbolPrint> prints,
  TablePrints tables,
) =>
    [
      for (final MapEntry(:key, value: table) in tables.entries)
        (
          key: key,
          similarity:
              prints.fold(
                0.0,
                (sum, print) =>
                    sum + (bestSymbol(print, table)?.similarity ?? 0),
              ) /
              max(1, prints.length),
        ),
    ]..sort((a, b) {
      final order = b.similarity.compareTo(a.similarity);
      return order != 0 ? order : a.key.compareTo(b.key);
    });
