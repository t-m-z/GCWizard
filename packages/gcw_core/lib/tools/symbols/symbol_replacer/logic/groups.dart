/// Gleiche Zeichen zusammenfassen und die Änderungen des Nutzers anwenden.
library;

import 'dart:convert';

import '../../../../domain/symbol_recognition/symbol_print.dart';
import '../../../../src/run_contract.dart';

/// Zeichen, die dasselbe bedeuten. [symbols] sind Nummern in Leserichtung,
/// aufsteigend.
final class SymbolGroup {
  final List<int> symbols;
  String? text;

  /// Bild der Symboltabelle, aus dem [text] stammt.
  String? name;
  double? similarity;
  SymbolGroup(this.symbols);
}

/// Jedes Zeichen kommt zu dem ähnlichsten vor ihm, wenn beide wenigstens zu
/// [same] Prozent gleich sind.
Future<List<SymbolGroup>> groupSymbols(
  List<SymbolPrint> prints,
  int same,
  RunContext ctx,
) async {
  final groups = <SymbolGroup>[];
  final of = <SymbolGroup>[];
  for (final (i, print) in prints.indexed) {
    var best = -1;
    var similarity = 0.0;
    for (var j = 0; j < i; j++) {
      final value = print.similarity(prints[j]);
      if (value > similarity) {
        similarity = value;
        best = j;
      }
    }
    if (best >= 0 && similarity >= same) {
      of.add(of[best]..symbols.add(i));
    } else {
      final group = SymbolGroup([i]);
      groups.add(group);
      of.add(group);
    }
    if (i % 20 == 0) await ctx.checkpoint();
  }
  return groups;
}

/// Was der Nutzer von Hand geändert hat. Gilt nur für dieses Bild und nur bei
/// genau [count] Zeichen: Findet das Tool mit anderen Einstellungen mehr oder
/// weniger, passen die Nummern nicht mehr.
typedef SymbolEdits = ({
  int count,

  /// Größe der Bilddatei; `null` heißt jedes Bild.
  int? bytes,

  /// Erst diese: Zeichen → Zeichen, zu dessen Gruppe es soll; zu sich selbst
  /// heißt eigene Gruppe.
  List<(int, int)> moves,

  /// Dann diese: Zeichen → Text seiner Gruppe.
  Map<int, String> texts,
});

/// Liest das Feld `letters`:
/// `{"count":9,"bytes":4711,"moves":[[3,1]],"texts":{"0":"A"}}`.
/// `null` bei einer anderen Form.
SymbolEdits? readEdits(String json) {
  if (json.trim().isEmpty)
    return (count: 0, bytes: null, moves: const [], texts: const {});

  try {
    final map = jsonDecode(json);
    if (map case {
      'count': final int count,
      'moves': final List<Object?> moves,
      'texts': final Map<String, Object?> texts,
    }) {
      return (
        count: count,
        bytes: map['bytes'] is int ? map['bytes'] as int : null,
        moves: [
          for (final move in moves)
            if (move case [final int from, final int to]) (from, to),
        ],
        texts: {
          for (final MapEntry(:key, :value) in texts.entries)
            if ((int.tryParse(key), value) case (final at?, final String text))
              at: text,
        },
      );
    }
    return null;
  } on FormatException {
    return null;
  }
}

/// Wendet [edits] an und liefert die Gruppen in Leserichtung.
List<SymbolGroup> editGroups(
  List<SymbolGroup> groups,
  SymbolEdits edits,
  int count,
) {
  if (edits.count != count) return groups;
  final result = [...groups];
  bool valid(int symbol) => symbol >= 0 && symbol < count;
  SymbolGroup of(int symbol) =>
      result.firstWhere((group) => group.symbols.contains(symbol));
  for (final (from, to) in edits.moves) {
    if (!valid(from) || !valid(to)) continue;
    final old = of(from);
    if (from == to) {
      if (old.symbols.length == 1) continue;
      result.add(SymbolGroup([from]));
    } else {
      final target = of(to);
      if (target == old) continue;
      target.symbols
        ..add(from)
        ..sort();
    }
    old.symbols.remove(from);
    if (old.symbols.isEmpty) result.remove(old);
  }
  for (final MapEntry(key: symbol, value: text) in edits.texts.entries) {
    if (!valid(symbol)) continue;
    of(symbol)
      ..text = text
      ..name = null
      ..similarity = null;
  }
  return result..sort((a, b) => a.symbols.first.compareTo(b.symbols.first));
}
