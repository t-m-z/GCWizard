/// Codebuch, dessen Codes für Buchstaben, Silben oder ganze Sätze stehen.
library;

import '../../src/display_input.dart';
import 'display_code.dart';

final class TelegraphBook {
  final Map<String, List<String>> _texts = {};
  final Map<String, String> _codes = {};
  late final List<String> _longestFirst;

  /// [lines] hat je Zeile `Code|Text`.
  TelegraphBook(String lines) {
    for (final line in lines.split('\n')) {
      final bar = line.indexOf('|');
      if (bar < 0) continue;
      final (code, text) = (line.substring(0, bar), line.substring(bar + 1));
      (_texts[code] ??= []).add(text);
      _codes[text.toLowerCase()] = code;
    }
    _longestFirst = _codes.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
  }

  /// Alle Lesarten eines Codes; die übliche steht zuerst.
  List<String> textsOf(String code) => _texts[code] ?? const [];

  String textOf(String code) => _texts[code]?.first ?? unknownDisplay;

  /// Codes für [text], Buchstabe für Buchstabe; mit [phrases] stattdessen für
  /// die längsten Einträge des Buchs. Was fehlt, entfällt.
  List<String> encode(String text, {bool phrases = false}) {
    final input = text.toLowerCase();
    final codes = <String>[];
    for (var i = 0; i < input.length;) {
      final entry = phrases
          ? _longestFirst.where((e) => input.startsWith(e, i)).firstOrNull
          : _codes.containsKey(input[i])
          ? input[i]
          : null;
      if (entry != null) codes.add(_codes[entry]!);
      i += entry?.length ?? 1;
    }
    return codes;
  }
}

/// Die Zeichen zu [codes]; jeder Code muss gültig sein.
List<Set<String>> displaysOf(DisplayInput input, Iterable<String> codes) => [
  for (final code in codes) input.notation!.read(code)!,
];
