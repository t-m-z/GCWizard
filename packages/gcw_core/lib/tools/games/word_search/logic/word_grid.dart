/// Buchstabengitter: Wörter markieren, entfernen, Lücken schließen.
library;

/// Feld ohne Buchstaben, auch in der Ausgabe. So lässt sich ein Rest wieder als
/// Gitter einfügen.
const gap = '·';

/// Bei mehreren Richtungen gilt für die Farbe die erste.
enum SearchDirection {
  horizontal([(1, 0)]),
  vertical([(0, 1)]),
  diagonal([(1, 1), (-1, 1)]);

  const SearchDirection(this.steps);

  /// Schritte nach rechts und nach unten.
  final List<(int, int)> steps;
}

enum GapMode { keep, down, up, left, right }

/// Je Feld, zu welcher Richtung ein Fund gehört.
typedef GridMarks = List<List<SearchDirection?>>;

final class WordGrid {
  /// Gleich lange Zeilen aus einzelnen Zeichen.
  final List<List<String>> rows;
  const WordGrid._(this.rows);

  /// Eine Zeile je Zeile in [text]. Leerzeichen, Tabulatoren und leere Zeilen
  /// zählen nicht, kurze Zeilen enden mit Lücken.
  factory WordGrid.parse(String text) {
    final rows = [
      for (final line in text.split(RegExp(r'[\r\n]+')))
        [
          for (final rune in line.replaceAll(RegExp(r'[ \t\f]'), '').runes)
            // Geschützte Leerzeichen waren in der alten App die Lücken.
            rune == 0xA0 ? gap : String.fromCharCode(rune),
        ],
    ]..removeWhere((row) => row.isEmpty);
    final width = rows.fold(0, (w, row) => row.length > w ? row.length : w);
    for (final row in rows) {
      row.addAll(List.filled(width - row.length, gap));
    }
    return WordGrid._(rows);
  }

  int get height => rows.length;
  int get width => rows.isEmpty ? 0 : rows.first.length;

  /// Markiert alle Stellen, an denen eines der [words] steht. Groß- und
  /// Kleinschreibung zählen nicht, ein Punkt passt auf jeden Buchstaben.
  GridMarks search(
    List<String> words,
    Set<SearchDirection> directions, {
    required bool reverse,
  }) {
    final letters = [
      for (final row in rows) [for (final letter in row) _upper(letter)],
    ];
    // „ß“ kann im Gitter auch als SS stehen.
    final wanted = {
      for (final word in words)
        for (final spelling in {word, word.replaceAll('ß', 'ss')})
          [
            for (final rune in spelling.runes)
              _upper(String.fromCharCode(rune)),
          ],
    };
    final marks = [
      for (final row in rows) List<SearchDirection?>.filled(row.length, null),
    ];
    for (final direction in SearchDirection.values.reversed) {
      if (!directions.contains(direction)) continue;
      for (final (stepX, stepY) in direction.steps) {
        for (final sign in [1, if (reverse) -1]) {
          final dx = stepX * sign, dy = stepY * sign;
          for (final word in wanted) {
            for (var y = 0; y < height; y++) {
              for (var x = 0; x < width; x++) {
                if (!_matches(letters, word, x, y, dx, dy)) continue;
                for (var i = 0; i < word.length; i++) {
                  marks[y + i * dy][x + i * dx] = direction;
                }
              }
            }
          }
        }
      }
    }
    return marks;
  }

  static bool _matches(
    List<List<String>> letters,
    List<String> word,
    int x,
    int y,
    int dx,
    int dy,
  ) {
    final endX = x + (word.length - 1) * dx, endY = y + (word.length - 1) * dy;
    if (endX < 0 || endY < 0) return false;
    if (endY >= letters.length || endX >= letters.first.length) return false;
    for (final (i, wanted) in word.indexed) {
      final letter = letters[y + i * dy][x + i * dx];
      if (letter == gap || (letter != wanted && wanted != '.')) return false;
    }
    return true;
  }

  /// Dasselbe Gitter mit Lücken an den markierten Stellen.
  WordGrid without(GridMarks marks) => WordGrid._([
    for (final (y, row) in rows.indexed)
      [
        for (final (x, letter) in row.indexed)
          marks[y][x] == null ? letter : gap,
      ],
  ]);

  /// Schiebt die Buchstaben in eine Richtung zusammen.
  WordGrid closeGaps(GapMode mode) => switch (mode) {
    GapMode.keep => this,
    GapMode.left => WordGrid._([for (final row in rows) _pack(row, false)]),
    GapMode.right => WordGrid._([for (final row in rows) _pack(row, true)]),
    GapMode.up || GapMode.down =>
      _turned
          .closeGaps(mode == GapMode.up ? GapMode.left : GapMode.right)
          ._turned,
  };

  static List<String> _pack(List<String> row, bool toEnd) {
    final letters = row.where((letter) => letter != gap);
    final gaps = List.filled(row.length - letters.length, gap);
    return toEnd ? [...gaps, ...letters] : [...letters, ...gaps];
  }

  /// Zeilen und Spalten vertauscht.
  WordGrid get _turned => WordGrid._([
    for (var x = 0; x < width; x++) [for (final row in rows) row[x]],
  ]);

  @override
  String toString() => rows.map((row) => row.join()).join('\n');
}

/// Großbuchstabe, wenn es dafür genau ein Zeichen gibt.
String _upper(String letter) {
  final upper = letter.toUpperCase();
  return upper.length == letter.length ? upper : letter;
}
