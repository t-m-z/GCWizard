/// Noten: Tonhöhe, Vorzeichen und Namen.
library;

enum Clef {
  treble(21, 4),
  alto(15, 4),
  bass(9, 3);

  /// Stufe der tiefsten Notenposition; eine Oktave hat sieben Stufen, C0 ist 0.
  final int lowest;

  /// Oktave für Namen ohne Oktave; ihre Noten liegen bei den fünf Linien.
  final int octave;

  const Clef(this.lowest, this.octave);
}

/// Positionen übereinander, von vier Hilfslinien unten bis fünf oben.
const notePositions = 28;

enum Accidental { flat, sharp }

/// [step] zählt die Stufen ab C0.
typedef Note = ({int step, Accidental? accidental});

const _letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];
const _syllables = ['do', 're', 'mi', 'fa', 'sol', 'la', 'si'];

String _sign(Accidental? accidental) => switch (accidental) {
  null => '',
  Accidental.flat => 'b',
  Accidental.sharp => '#',
};

/// Zum Beispiel `F#4`.
String scientificName(Note note) => '${englishName(note)}${note.step ~/ 7}';

String englishName(Note note) =>
    '${_letters[note.step % 7]}${_sign(note.accidental)}';

String italianName(Note note) {
  final name = _syllables[note.step % 7];
  return name[0].toUpperCase() + name.substring(1) + _sign(note.accidental);
}

String germanName(Note note) {
  final letter = _letters[note.step % 7];
  final name = letter == 'B' ? 'H' : letter;
  return switch ((note.accidental, name)) {
    (null, _) => name,
    (Accidental.sharp, _) => '${name}is',
    (Accidental.flat, 'H') => 'B',
    (Accidental.flat, 'E' || 'A') => '${name}s',
    (Accidental.flat, _) => '${name}es',
  };
}

/// Ausgeschriebene Vorzeichen stehen nach einem Leerzeichen.
final _flatWord = RegExp(
  r'\s+(flat|bemolle?|b[ée]mol)\b',
  caseSensitive: false,
);
final _sharpWord = RegExp(
  r'\s+(sharp|di[èe]se|diesis|sostenido)\b',
  caseSensitive: false,
);

/// Die einzelnen Notennamen in [text].
List<String> noteTokens(String text) => [
  for (final token
      in text
          .replaceAll(_flatWord, '♭')
          .replaceAll(_sharpWord, '♯')
          .split(RegExp(r'[\s,;|-]+')))
    if (token.isNotEmpty) token,
];

final _name = RegExp(
  r'^(do|r[eé]|mi|fa|sol|la|si|[a-h])(♯|#|is|♭|b|es|s)?([0-9])?$',
  caseSensitive: false,
);

/// Liest einen Namen wie `C`, `Fis`, `Bb4` oder `Sol#`; `null`, wenn es keiner
/// ist. Mit [german] heißt ein bloßes `B` H mit Vorzeichen, sonst H.
Note? readNote(String token, {required bool german, int? octave}) {
  final match = _name.firstMatch(token);
  if (match == null) return null;
  final name = match[1]!.toLowerCase().replaceAll('é', 'e');
  final sign = match[2]?.toLowerCase();
  octave = int.tryParse(match[3] ?? '') ?? octave;
  // `s` steht nur in Es und As.
  if (octave == null || sign == 's' && name != 'e' && name != 'a') return null;
  final letter = name == 'h' ? 'B' : name.toUpperCase();
  final step = name.length > 1
      ? _syllables.indexOf(name)
      : _letters.indexOf(letter);
  return (
    step: octave * 7 + step,
    accidental: switch (sign) {
      '♯' || '#' || 'is' => Accidental.sharp,
      null => german && name == 'b' ? Accidental.flat : null,
      _ => Accidental.flat,
    },
  );
}
