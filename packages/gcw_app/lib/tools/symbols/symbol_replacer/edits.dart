/// Änderungen von Hand im Feld `letters`. Die Form steht im Kern bei
/// `readEdits` (`symbol_replacer/logic/groups.dart`).
library;

import 'dart:convert';

final class Edits {
  Edits._(this.count, this.bytes, this._moves, this._texts);

  /// Zahl der Zeichen und Größe der Bilddatei, für die sie gelten.
  final int count, bytes;
  final List<List<int>> _moves;
  final Map<String, String> _texts;

  int get length => _moves.length + _texts.length;

  /// Liest [json]; gehört es zu einem anderen Bild, geht es leer los.
  factory Edits.read(String json, {required int count, required int bytes}) {
    try {
      if (jsonDecode(json)
          case {
            'count': final int c,
            'bytes': final int b,
            'moves': final List<Object?> moves,
            'texts': final Map<String, Object?> texts,
          }
          when c == count && b == bytes) {
        return Edits._(
          count,
          bytes,
          [
            for (final move in moves)
              if (move case [final int from, final int to]) [from, to],
          ],
          {
            for (final MapEntry(:key, :value) in texts.entries)
              if (value is String) key: value,
          },
        );
      }
    } on FormatException {
      // Leer oder kein JSON: ohne Änderungen anfangen.
    }
    return Edits._(count, bytes, [], {});
  }

  String toJson() => jsonEncode({
    'count': count,
    'bytes': bytes,
    'moves': _moves,
    'texts': _texts,
  });

  /// Alle Zeichen in [group] stehen für [text].
  void setText(List<int> group, String text) {
    _forget(group);
    _texts['${group.first}'] = text;
  }

  /// [symbol] bekommt eine eigene Gruppe, der Rest von [group] behält den Text.
  void split(int symbol, List<int> group) {
    final text = _forget(group);
    _moves.add([symbol, symbol]);
    if (text != null) {
      _texts['${group.firstWhere((other) => other != symbol)}'] = text;
    }
  }

  /// [group] gehört ab jetzt zur Gruppe von [target].
  void join(List<int> group, int target) {
    _forget(group);
    _moves.addAll([
      for (final symbol in group) [symbol, target],
    ]);
  }

  String? _forget(List<int> group) {
    String? text;
    for (final symbol in group) {
      text = _texts.remove('$symbol') ?? text;
    }
    return text;
  }
}
