/// Normalisierung für die Suche (THM-93, L10N-013). Reine Funktionen.
///
/// Diese Datei importiert nichts: Der Generator nutzt sie, bevor es die
/// erzeugten Dateien gibt.
library;

/// Buchstaben mit Akzent → Ersatz. Umlaute werden wie in der alten App zu zwei
/// Buchstaben, damit „Zaehler“ auch „Zähler“ findet.
const _folds = {
  'ae': 'äæ',
  'oe': 'öœ',
  'ue': 'ü',
  'ss': 'ß',
  'th': 'þ',
  'a': 'àáâãåāăą',
  'c': 'çćĉċč',
  'd': 'ďđð',
  'e': 'èéêëēĕėęě',
  'g': 'ĝğġģ',
  'h': 'ĥħ',
  'i': 'ìíîïĩīĭįı',
  'j': 'ĵ',
  'k': 'ķ',
  'l': 'ĺļľŀł',
  'n': 'ñńņňŉ',
  'o': 'òóôõøōŏő',
  'r': 'ŕŗř',
  's': 'śŝşšș',
  't': 'ţťŧț',
  'u': 'ùúûũūŭůűų',
  'w': 'ŵ',
  'y': 'ýÿŷ',
  'z': 'źżž',
  'α': 'ά',
  'ε': 'έ',
  'η': 'ή',
  'ι': 'ίϊΐ',
  'ο': 'ό',
  'υ': 'ύϋΰ',
  'ω': 'ώ',
  'σ': 'ς',
};

final Map<String, String> _fold = {
  for (final MapEntry(key: plain, value: accented) in _folds.entries)
    for (final letter in accented.split('')) letter: plain,
};

final _allowed = RegExp('[a-z0-9α-ω¥]');

/// Ein Zeichen in Suchform; leer, wenn es für die Suche nicht zählt.
String _normalizeChar(String char) => [
  for (final letter in char.toLowerCase().split(''))
    _fold[letter] ?? (_allowed.hasMatch(letter) ? letter : ''),
].join();

/// Kleinbuchstaben ohne Akzente, nur `a-z0-9`, griechische Buchstaben und `¥`.
/// Leerzeichen und Satzzeichen entfallen: „ROT-13“ → `rot13`.
String normalizeSearch(String text) =>
    text.split('').map(_normalizeChar).join();

/// Die Wörter eines Textes, wie er dasteht.
List<String> searchWords(String text) =>
    text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();

/// Ein Eintrag des Suchindex: jedes Wort in Suchform, getrennt durch genau ein
/// Leerzeichen. Das n-te Wort gehört zum n-ten Wort aus [searchWords].
String indexText(String text) =>
    searchWords(text).map(normalizeSearch).join(' ');

/// Stellen in [text], an denen eines der [words] (in Suchform) steht:
/// `(Anfang, Ende)` aufsteigend, ohne Überschneidung.
List<(int, int)> searchMatches(String text, Iterable<String> words) {
  final normalized = StringBuffer();
  final origin = <int>[]; // Zeichen in Suchform → Stelle in [text]
  for (var i = 0; i < text.length; i++) {
    final part = _normalizeChar(text[i]);
    normalized.write(part);
    origin.addAll(List.filled(part.length, i));
  }
  final marked = List.filled(text.length, false);
  for (final word in words) {
    if (word.isEmpty) continue;
    for (final match in word.allMatches('$normalized')) {
      marked.fillRange(origin[match.start], origin[match.end - 1] + 1, true);
    }
  }
  final ranges = <(int, int)>[];
  for (var i = 0; i < marked.length; i++) {
    if (!marked[i]) continue;
    final start = i;
    while (i < marked.length && marked[i]) {
      i++;
    }
    ranges.add((start, i));
  }
  return ranges;
}
