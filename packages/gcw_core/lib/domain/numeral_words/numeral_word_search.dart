/// Zahlwörter in Texten finden (ARC-027).
library;

import '../../src/output.dart' show TextMark;
import 'compound_words.dart';
import 'numeral_words.dart';

/// Ein Fund: Stelle im Text von [at] bis vor [end], Wert, Wort und Sprache.
/// Ziffern und die Zeichen `°` und `.` haben keine Sprache.
typedef NumeralHit = ({
  int at,
  int end,
  String value,
  String word,
  String? language,
});

/// So viele Wörter eines Texts können höchstens zusammen eine Zahl sein.
const _longestSpan = 14;

final _token = RegExp(r"[\p{L}\p{M}\p{N}'’ʼ]+|[°.]", unicode: true);
final _number = RegExp(r'^[0-9]+$');

/// Ganze Zahlwörter in [text], je Stelle das längste. Punkte zählen wie in der
/// alten App immer, auch am Satzende.
List<NumeralHit> findNumeralWords(
  String text,
  Iterable<String> languages, {
  bool numbers = false,
}) {
  final tokens = _token.allMatches(text).toList();
  final folded = [for (final token in tokens) foldNumeralWord(token[0]!)];
  final hits = <NumeralHit>[
    for (final token in tokens)
      if (token[0] == '°' ||
          token[0] == '.' ||
          (numbers && _number.hasMatch(token[0]!)))
        (
          at: token.start,
          end: token.end,
          value: token[0]!,
          word: token[0]!,
          language: null,
        ),
  ];
  // Der Abstand zum nächsten Wort: `-`, Leerraum oder, wenn etwas anderes
  // dazwischensteht, das Ende der Suche.
  final gaps = [
    for (var i = 0; i + 1 < tokens.length; i++)
      switch (text.substring(tokens[i].end, tokens[i + 1].start)) {
        '-' => '-',
        final gap when gap.isNotEmpty && gap.trim().isEmpty => ' ',
        _ => null,
      },
  ];
  for (final language in languages) {
    final words = foldedNumeralWords(language);
    final spaced = spacedNumeralLanguages.contains(language);
    final longest = spaced
        ? _longestSpan
        : words.keys.fold<int>(1, (most, word) {
            final parts =
                ' '.allMatches(word).length + '-'.allMatches(word).length + 1;
            return parts > most ? parts : most;
          });
    var i = 0;
    while (i < tokens.length) {
      String? value;
      var end = i;
      var span = '';
      for (var j = i; j < tokens.length && j < i + longest; j++) {
        span += folded[j];
        if (span.isNotEmpty) {
          final found =
              words[span]?.$2 ??
              readCompoundNumeral(span, language)?.toString();
          if (found != null) {
            value = found;
            end = j;
          }
        }
        if (j >= gaps.length || gaps[j] == null) break;
        span += gaps[j]!;
      }
      if (value != null) {
        hits.add((
          at: tokens[i].start,
          end: tokens[end].end,
          value: value,
          word: text.substring(tokens[i].start, tokens[end].end),
          language: language,
        ));
      }
      i = end + 1;
    }
  }
  return _sorted(hits);
}

/// Zahlwörter an jeder Stelle von [text], auch mitten im Wort und über
/// Wortgrenzen hinweg: „wacht“ enthält „acht“.
List<NumeralHit> findNumeralWordParts(
  String text,
  Iterable<String> languages, {
  bool numbers = false,
}) {
  // Gesucht wird nur in den Buchstaben und Ziffern; `places` nennt zu jedem
  // Zeichen davon seine Stelle in [text].
  final letters = StringBuffer();
  final places = <TextMark>[];
  var place = 0;
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    final kept = _letters(char.toLowerCase());
    letters.write(kept);
    places.addAll(
      List.filled(kept.length, (start: place, end: place + char.length)),
    );
    place += char.length;
  }
  final plain = '$letters';
  // Ohne Akzente wird der Text länger; `origin` führt an die Stelle zurück.
  final folded = StringBuffer();
  final origin = <int>[];
  for (final (i, letter) in plain.split('').indexed) {
    final part = foldNumeralWord(letter);
    folded.write(part);
    origin.addAll(List.filled(part.length, i));
  }
  final hits = <NumeralHit>[
    if (numbers)
      for (final match in RegExp('[0-9]+').allMatches(plain))
        (
          at: places[match.start].start,
          end: places[match.end - 1].end,
          value: match[0]!,
          word: match[0]!,
          language: null,
        ),
  ];
  for (final language in languages) {
    final exact = _exactLanguages.contains(language);
    final searched = exact ? plain : '$folded';
    final byLength = <int, Map<String, (String, String)>>{};
    final words = exact
        ? {
            for (final (word, value) in numeralWords[language]!)
              word.toLowerCase(): (word, value),
          }
        : foldedNumeralWords(language);
    for (final MapEntry(:key, :value) in words.entries) {
      final letters = _letters(key);
      (byLength[letters.length] ??= {})[letters] = value;
    }
    for (final MapEntry(key: length, value: words) in byLength.entries) {
      for (var at = 0; at + length <= searched.length; at++) {
        final last = at + length - 1;
        if (words[searched.substring(at, at + length)] case (
          final word,
          final value,
        )) {
          hits.add((
            at: places[exact ? at : origin[at]].start,
            end: places[exact ? last : origin[last]].end,
            value: value,
            word: word,
            language: language,
          ));
        }
      }
    }
  }
  return _sorted(hits);
}

/// Hier unterscheiden Akzente und Umlaute die Wörter, darum zählen sie bei der
/// Suche nach Wortteilen: „zwölf“ enthält kein „elf“.
const _exactLanguages = {
  'danish',
  'finnish',
  'german',
  'hungarian',
  'norwegian',
  'slovak',
  'swedish',
  'turkish',
};

String _letters(String text) =>
    text.replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]', unicode: true), '');

/// Nach Stelle, bei gleicher Stelle kürzere Wörter zuerst.
List<NumeralHit> _sorted(List<NumeralHit> hits) {
  final order = {
    for (final (i, language) in numeralWords.keys.indexed) language: i,
  };
  return hits..sort((a, b) {
    if (a.at != b.at) return a.at.compareTo(b.at);
    if (a.word.length != b.word.length) {
      return a.word.length.compareTo(b.word.length);
    }
    return (order[a.language] ?? -1).compareTo(order[b.language] ?? -1);
  });
}

/// Die Werte hintereinander; an einer Stelle mit mehreren Werten durch `/`.
String joinNumeralHits(List<NumeralHit> hits) {
  final values = <int, Set<String>>{};
  for (final hit in hits) {
    (values[hit.at] ??= {}).add(hit.value);
  }
  return values.values.map((at) => at.join('/')).join(' ');
}
