/// Ave-Maria-Code nach Johannes Trithemius: Buchstabe ↔ lateinisches Wort
/// (TOOL-006). Übernommen aus der alten App.
///
/// Zu jedem Buchstaben gibt es zwei Wörter. Die alte App wählte zufällig; hier
/// wechseln sie sich ab, denn ein Lauf bekommt keinen Zufall (RUN-006) und
/// gleiche Eingaben sollen gleiche Ergebnisse liefern.
///
/// https://practice.nationalcybercup.org/cryptography/avemaria
/// https://books.google.de/books?id=fQdCAAAAcAAJ&pg=PP1
/// http://www.esotericarchives.com/tritheim/stegano.htm
/// https://www.dcode.fr/trithemius-ave-maria
library;

const _words = {
  'A': ('deus', 'clemens'),
  'B': ('creator', 'clementissimus'),
  'C': ('conditor', 'pius'),
  'D': ('piissimus', 'opifex'),
  'E': ('magnus', 'dominus'),
  'F': ('excelsus', 'dominator'),
  'G': ('maximus', 'consolator'),
  'H': ('arbiter', 'optimus'),
  'I': ('iudex', 'sapientissimus'),
  'K': ('illuminator', 'inuisibilis'),
  'L': ('illustrator', 'immortalis'),
  'M': ('rector', 'aeternus'),
  'N': ('rex', 'sempiternus'),
  'O': ('imperator', 'gloriosus'),
  'P': ('gubernator', 'fortissimus'),
  'Q': ('factor', 'sanctissimus'),
  'R': ('fabricator', 'incompraehensibilis'),
  'S': ('conseruator', 'omnipotens'),
  'T': ('redemptor', 'pacificus'),
  'U': ('auctor', 'misericors'),
  'X': ('princeps', 'misericordissimus'),
  'Y': ('pastor', 'conctipotens'),
  'Z': ('moderator', 'magnificus'),
};

/// Diese Buchstaben fehlen dem Alphabet des Trithemius.
const _substitutes = {'J': 'I', 'V': 'U', 'W': 'U'};

final _letters = {
  for (final MapEntry(key: letter, value: words) in _words.entries) ...{
    words.$1: letter,
    words.$2: letter,
  },
};

/// Die Eingabe kennt nur Buchstaben und Leerraum; Satzzeichen, Ziffern und
/// Umlaute entfallen, wie im Eingabefeld der alten App.
String _clean(String input) =>
    input.replaceAll(RegExp(r'[^a-zA-Z \t\n\r]'), '');

final _lineBreaks = RegExp(r'[\t\n\r]');
final _gaps = RegExp(' {2,}');

/// Text → Wörter. Leerraum zwischen den Wörtern des Textes wird zur Lücke aus
/// drei Leerzeichen, die [decodeAveMaria] wieder als Leerzeichen liest. Die alte
/// App ließ einzelne Leerzeichen weg (siehe `packages/README.md`).
String encodeAveMaria(String input) {
  final used = <String, int>{};
  String wordFor(String char) {
    final letter = _substitutes[char] ?? char;
    final (first, second) = _words[letter]!;
    final count = used.update(letter, (n) => n + 1, ifAbsent: () => 0);
    return count.isEven ? first : second;
  }

  final parts = _clean(input).toUpperCase().trim().split(RegExp(r'\s+'));
  return [for (final part in parts) part.split('').map(wordFor).join(' ')]
      .join('   ');
}

/// Wörter → Text. Mehrere Leerzeichen oder Zeilenumbrüche werden zu einem
/// Leerzeichen, ebenso jedes unbekannte Wort.
String decodeAveMaria(String input) => _clean(input)
    .toLowerCase()
    .replaceAll(_lineBreaks, ' ')
    .split(_gaps)
    .map((part) => part.split(' ').map((word) => _letters[word] ?? ' ').join())
    .join(' ')
    .trim();
