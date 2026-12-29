/// Morsecode in fünf Fassungen, von Samuel Morses Patent bis zum heutigen
/// Standard.
library;

/// Kurze Pause innerhalb eines Zeichens, nur im amerikanischen Morsecode.
const _gap = '\u202F';

/// Trennt Zeichen in der Ausgabe: breiter als [_gap].
const _separator = '\u2003';

/// Eine Fassung des Morsecodes: Zeichen → Punkte und Striche. Haben zwei
/// Zeichen denselben Code, liest das Entschlüsseln das erste.
///
/// `-` Strich, `–` langer Strich, `―` sehr langer Strich.
enum MorseCode {
  itu({
    'A': '.-',
    'B': '-...',
    'C': '-.-.',
    'D': '-..',
    'E': '.',
    'F': '..-.',
    'G': '--.',
    'H': '....',
    'I': '..',
    'J': '.---',
    'K': '-.-',
    'L': '.-..',
    'M': '--',
    'N': '-.',
    'O': '---',
    'P': '.--.',
    'Q': '--.-',
    'R': '.-.',
    'S': '...',
    'T': '-',
    'U': '..-',
    'V': '...-',
    'W': '.--',
    'X': '-..-',
    'Y': '-.--',
    'Z': '--..',
    '1': '.----',
    '2': '..---',
    '3': '...--',
    '4': '....-',
    '5': '.....',
    '6': '-....',
    '7': '--...',
    '8': '---..',
    '9': '----.',
    '0': '-----',
    'À': '.--.-',
    'Å': '.--.-',
    'Ä': '.-.-',
    'È': '.-..-',
    'É': '..-..',
    'Ö': '---.',
    'Ü': '..--',
    'ß': '...--..',
    'Ñ': '--.--',
    'CH': '----',
    '.': '.-.-.-',
    ',': '--..--',
    ':': '---...',
    ';': '-.-.-.',
    '?': '..--..',
    '@': '.--.-.',
    '-': '-....-',
    '_': '..--.-',
    '(': '-.--.',
    ')': '-.--.-',
    "'": '.----.',
    '=': '-...-',
    '+': '.-.-.',
    '/': '-..-.',
    '!': '-.-.--',
    '&': '.-...',
    '"': '.-..-.',
  }),

  /// https://patentimages.storage.googleapis.com/bb/4a/53/3d3b9d7e4c8619/US1647.pdf
  patent1838(
    {
      'A': '...',
      'B': '..\u202F..',
      'C': '.\u202F..',
      'D': '...\u202F.',
      'E': '.',
      'F': '.\u202F...',
      'G': '..\u202F.',
      'H': '....',
      'I': '.-',
      'J': '..\u202F.',
      'K': '-.-',
      'L': '–',
      'M': '-..',
      'N': '-.',
      'O': '..',
      'P': '.....',
      'Q': '-.-.',
      'R': '.\u202F.',
      'S': '.-.',
      'T': '--.',
      'U': '.--',
      'V': '-',
      'W': '..-',
      'X': '--',
      'Y': '.-',
      'Z': '.-.',
      '1': '.',
      '2': '..',
      '3': '...',
      '4': '....',
      '5': '.....',
      '6': '......',
      '7': '.......',
      '8': '........',
      '9': '.........',
      '0': '..........',
    },
    readOnly: {
      '5': '-',
      '6': '-.',
      '7': '-..',
      '8': '-...',
      '9': '-....',
      '0': '--',
    },
  ),

  /// https://en.wikipedia.org/wiki/American_Morse_code
  vail1844({
    'A': '.-',
    'B': '-...',
    'C': '..\u202F.',
    'D': '-..',
    'E': '.',
    'F': '.-.',
    'G': '--.',
    'H': '....',
    'I': '..',
    'J': '-.-.',
    'K': '-.-',
    'L': '–',
    'M': '--',
    'N': '-.',
    'O': '.\u202F.',
    'P': '.....',
    'Q': '..-.',
    'R': '.\u202F..',
    'S': '...',
    'T': '-',
    'U': '..-',
    'V': '...-',
    'W': '.--',
    'X': '.-..',
    'Y': '..\u202F..',
    'Z': '...\u202F.',
    '1': '.--.',
    '2': '..-..',
    '3': '...-.',
    '4': '....-',
    '5': '---',
    '6': '......',
    '7': '--..',
    '8': '-....',
    '9': '-..-',
    '0': '―',
    '.': '..--..',
    ',': '.-.-',
    '?': '-..-.',
    '!': '---.',
    '&': '.\u202F...',
  }),
  gerke({
    'A': '.-',
    'B': '-...',
    'C': '-.-.',
    'D': '-..',
    'E': '.',
    'F': '..-.',
    'G': '--.',
    'H': '....',
    'I': '..',
    'J': '..',
    'K': '-.-',
    'L': '.-..',
    'M': '--',
    'N': '-.',
    'O': '.-...',
    'P': '.....',
    'Q': '--.-',
    'R': '.-.',
    'S': '...',
    'T': '-',
    'U': '..-',
    'V': '...-',
    'W': '.--',
    'X': '..-...',
    'Y': '--...',
    'Z': '.--..',
    '1': '.--.',
    '2': '..-..',
    '3': '...-.',
    '4': '....-',
    '5': '---',
    '6': '......',
    '7': '--..',
    '8': '-....',
    '9': '-..-',
    '0': '―',
    'Ä': '.-.-',
    'Ö': '---.',
    'Ü': '..--',
    'CH': '----',
  }),

  /// Zwei Reihen von Punkten: `.` unten und `-` oben, geschrieben als `·`.
  steinheil({
    'A': '.-.',
    'B': '.--.',
    'C': '..-',
    'D': '-.',
    'E': '.',
    'F': '.--',
    'G': '--.',
    'H': '----',
    'I': '-',
    'J': '-',
    'K': '..-',
    'L': '-..',
    'M': '---',
    'N': '--',
    'O': '...',
    'P': '-..-',
    'R': '..',
    'S': '..--',
    'T': '.-',
    'U': '-.-',
    'V': '-.-',
    'W': '-.-.',
    'Z': '--..',
    '1': '.---',
    '2': '-.--',
    '3': '--.-',
    '4': '---.',
    '5': '-...',
    '6': '.-..',
    '7': '..-.',
    '8': '...-',
    '9': '--.',
    '0': '...',
    'CH': '....',
    'SCH': '.-.-',
  });

  const MorseCode(this.codes, {this.readOnly = const {}});

  final Map<String, String> codes;

  /// Weitere Schreibweisen, die nur beim Lesen gelten.
  final Map<String, String> readOnly;

  /// Alle Zeichen mit dem Code [code].
  List<String> read(String code) => [
    for (final map in [codes, readOnly])
      for (final MapEntry(:key, :value) in map.entries)
        if (value == code) key,
  ];
}

/// Wörter von [input] als Codes der einzelnen Zeichen. Zeichen ohne Code
/// fallen weg.
List<List<String>> morseWords(String input, [MorseCode code = MorseCode.itu]) =>
    [
      for (final word in input.split(RegExp(r'\s+')))
        [
          // ß wird im Browser sonst zu SS.
          for (final char in word.split(''))
            ?code.codes[char == 'ß' ? char : char.toUpperCase()],
        ],
    ].where((word) => word.isNotEmpty).toList();

/// Schreibt [input] als Morsecode, Wörter durch `|` getrennt.
String encodeMorse(String input, MorseCode code) {
  final text = morseWords(
    input,
    code,
  ).map((word) => word.join(_separator)).join('$_separator|$_separator');
  return code == MorseCode.steinheil ? text.replaceAll('-', '·') : text;
}

/// Liest Morsecode. `|` und `/` trennen Wörter, alles andere trennt Zeichen;
/// `~` steht für die kurze Pause. Unbekannte Codes werden `□`.
///
/// `ambiguous` nennt die benutzten Codes, die mehrere Zeichen bedeuten können.
({String text, Map<String, List<String>> ambiguous}) decodeMorse(
  String input,
  MorseCode code,
) {
  final longDash = code == MorseCode.patent1838 || code == MorseCode.vail1844;
  final morse = input
      .replaceAll('\u2060', '')
      .replaceAll('~', _gap)
      .replaceAll('·', code == MorseCode.steinheil ? '-' : '.')
      .replaceAll(RegExp('[•᛫⦁●∘◦]'), '.')
      .replaceAll(RegExp('[˗−‒]'), '-')
      .replaceAll(RegExp('[–—]'), longDash ? '–' : '-');
  final text = StringBuffer();
  final ambiguous = <String, List<String>>{};
  for (final match in RegExp('[|/]|[.―–$_gap-]+').allMatches(morse)) {
    final group = match[0]!;
    if (group == '|' || group == '/') {
      text.write(' ');
      continue;
    }
    final trimmed = group.replaceAll(RegExp('^$_gap+|$_gap+\$'), '');
    if (trimmed.isEmpty) continue;
    final chars = code.read(trimmed);
    text.write(chars.firstOrNull ?? '□');
    if (chars.length > 1) ambiguous[trimmed] = chars;
  }
  return (text: '$text', ambiguous: ambiguous);
}

/// Internationaler Morsecode nur aus `.`, `-` und Leerzeichen: eines zwischen
/// Zeichen, zwei zwischen Wörtern.
String morseSignals(String input) =>
    morseWords(input).map((word) => word.join(' ')).join('  ');

/// Kehrt [morseSignals] um.
String readMorseSignals(String signals) => decodeMorse(
  signals.trim().replaceAll(RegExp(' {2,}'), ' | '),
  MorseCode.itu,
).text;
