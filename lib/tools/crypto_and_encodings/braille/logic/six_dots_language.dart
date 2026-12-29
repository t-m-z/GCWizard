/// Codetabellen der Brailleschrift mit sechs Punkten: Deutsch (Vollschrift),
/// Englisch und Französisch.
///
/// Ein Zeichen steht als Liste von Zellen, jede Zelle als Punktnummern. Quellen:
/// „Das System der deutschen Brailleschrift“, „Rules of Unified English
/// Braille“, „Code braille français uniformisé“ und die Tabellen von liblouis
/// (`de-g0`, `en-ueb-g1`, `en-ueb-g2`, `fr-bfu-comp6`).
library;

const brailleNumberSign = '3456';

const brailleLetters = <String, String>{
  'a': '1',
  'b': '12',
  'c': '14',
  'd': '145',
  'e': '15',
  'f': '124',
  'g': '1245',
  'h': '125',
  'i': '24',
  'j': '245',
  'k': '13',
  'l': '123',
  'm': '134',
  'n': '1345',
  'o': '135',
  'p': '1234',
  'q': '12345',
  'r': '1235',
  's': '234',
  't': '2345',
  'u': '136',
  'v': '1236',
  'w': '2456',
  'x': '1346',
  'y': '13456',
  'z': '1356',
};

/// Ziffern sind die Buchstaben a bis j.
const brailleDigits = <String, String>{
  '1': '1',
  '2': '12',
  '3': '14',
  '4': '145',
  '5': '15',
  '6': '124',
  '7': '1245',
  '8': '125',
  '9': '24',
  '0': '245',
};

/// Wie Großbuchstaben angekündigt werden.
enum BrailleCapitals {
  /// 46 vor einem Wort mit großem Anfang, 45 vor Großbuchstaben, 6 vor kleinen.
  german,

  /// Ein Zeichen vor einem Buchstaben, doppelt vor einem Wort.
  doubled,
}

final class SixDotsLanguage {
  /// Umlaute, Akzente und Kürzungen aus mehreren Buchstaben.
  final Map<String, String> letters;

  /// Kürzungen, die nur zwischen zwei Buchstaben gelten; sonst ist die Zelle ein
  /// Satzzeichen.
  final Map<String, String> middle;

  /// Satz- und Sonderzeichen, Zellen durch Leerzeichen getrennt.
  final Map<String, String> signs;

  /// Weitere Schreibweisen, die nur beim Lesen gelten.
  final Map<String, String> alsoRead;

  /// Zeichen, die am Anfang und am Ende gleich aussehen, etwa `()`; sie wechseln
  /// sich beim Lesen ab.
  final List<String> twins;

  final BrailleCapitals capitals;

  /// Zelle vor einem Großbuchstaben.
  final String capital;

  /// Beendet eine Zahl, wenn ein Buchstabe von a bis j folgt.
  final String numberEnd;

  /// Zeichen, die in einer Zahl stehen dürfen.
  final String inNumbers;

  /// Ziffern und Rechenzeichen der Notation Antoine, die nach [antoineSign] bis
  /// zum nächsten Leerzeichen gelten.
  final Map<String, String> antoine;

  const SixDotsLanguage({
    required this.letters,
    required this.signs,
    required this.capitals,
    required this.capital,
    required this.numberEnd,
    this.middle = const {},
    this.alsoRead = const {},
    this.twins = const [],
    this.inNumbers = ',.',
    this.antoine = const {},
  });
}

/// Kündigt die Notation Antoine an.
const antoineSign = '6';

const germanBraille = SixDotsLanguage(
  letters: {
    'ä': '345',
    'ö': '246',
    'ü': '1256',
    'ß': '2346',
    'au': '16',
    'eu': '126',
    'ei': '146',
    'ch': '1456',
    'sch': '156',
    'st': '23456',
    'äu': '34',
    'ie': '346',
  },
  signs: {
    ',': '2',
    ';': '23',
    ':': '25',
    '-': '36',
    '?': '26',
    '!': '235',
    '(': '2356',
    ')': '2356',
    '„': '236',
    '“': '356',
    '.': '3',
    "'": '6',
    '§': '346',
    '[': '6 2356',
    ']': '6 2356',
    '@': '4 345',
    '°': '4 356',
    '_': '4 456',
    '&': '5 136',
    '/': '5 2',
    '|': '456 123',
    r'\': '4 34',
    '%': '3456 245 356',
    '‰': '3456 245 356 356',
    '+': '4 235',
    '=': '4 2356',
    '<': '4 246 3',
    '>': '4 135 2',
    '^': '4 2346',
    '*': '6 35',
    '÷': '4 25',
    '×': '4 236',
  },
  // Schreibweisen der alten App; 5 36 steht in der Fassung von 2018.
  alsoRead: {
    '4 346': '^',
    '4 35': '*',
    '4 35 35': '"',
    '4 25 25': '÷',
    '5 36': '|',
  },
  twins: ['()', '[]'],
  capitals: BrailleCapitals.german,
  capital: '46',
  numberEnd: '6',
  inNumbers: ',.:',
);

const englishBraille = SixDotsLanguage(
  letters: {
    'and': '12346',
    'for': '123456',
    'of': '12356',
    'the': '2346',
    'with': '23456',
    'ch': '16',
    'gh': '126',
    'sh': '146',
    'th': '1456',
    'wh': '156',
    'ed': '1246',
    'er': '12456',
    'ou': '1256',
    'ow': '246',
    'st': '34',
    'ing': '346',
    'ar': '345',
    'en': '26',
    'in': '35',
  },
  middle: {'ea': '2', 'bb': '23', 'cc': '25', 'ff': '235', 'gg': '2356'},
  signs: {
    ',': '2',
    ';': '23',
    ':': '25',
    '-': '36',
    '.': '256',
    '?': '236',
    '!': '235',
    "'": '3',
    '§': '45 234',
    '@': '4 1',
    '°': '45 245',
    '&': '4 12346',
    '/': '456 34',
    '|': '456 1256',
    '"': '6 2356',
    '%': '46 356',
    '_': '46 36',
    r'\': '456 16',
    '#': '456 1456',
    '~': '4 35',
    '[': '46 126',
    ']': '46 345',
    '{': '456 126',
    '}': '456 345',
    '(': '5 126',
    ')': '5 345',
    '“': '45 236',
    '”': '45 356',
    '«': '456 236',
    '»': '456 356',
    '‘': '6 236',
    '’': '6 356',
    '+': '5 235',
    '=': '5 2356',
    '<': '4 126',
    '>': '4 345',
    '^': '4 26',
    '*': '5 35',
    '÷': '5 34',
    '×': '5 236',
  },
  alsoRead: {'356': '”'},
  capitals: BrailleCapitals.doubled,
  capital: '6',
  numberEnd: '56',
);

const frenchBraille = SixDotsLanguage(
  letters: {
    'à': '12356',
    'â': '16',
    'ç': '12346',
    'è': '2346',
    'é': '123456',
    'ê': '126',
    'ë': '1246',
    'î': '146',
    'ï': '12456',
    'ô': '1456',
    'œ': '246',
    'ù': '23456',
    'û': '156',
    'ü': '1256',
  },
  signs: {
    ',': '2',
    ';': '23',
    ':': '25',
    '-': '36',
    '.': '256',
    '?': '26',
    '!': '235',
    '(': '236',
    ')': '356',
    '«': '2356',
    '»': '2356',
    "'": '3',
    '/': '34',
    '@': '345',
    '[': '45 236',
    ']': '356 12',
    '{': '6 6 236',
    '}': '356 3 3',
    '§': '5 1234',
    '&': '5 123456',
    '°': '5 135',
    '%': '5 346',
    '‰': '5 346 346',
    '_': '5 36',
    r'\': '5 34',
    '#': '5 3456',
    '~': '5 26',
    '+': '6 235',
    '=': '6 2356',
    '<': '5 126',
    '>': '5 345',
    '*': '5 35',
    '÷': '6 25',
    '×': '6 35',
  },
  twins: ['«»'],
  capitals: BrailleCapitals.doubled,
  capital: '46',
  numberEnd: '56',
  inNumbers: ',.:',
  antoine: {
    '16': '1',
    '126': '2',
    '146': '3',
    '1456': '4',
    '156': '5',
    '1246': '6',
    '12456': '7',
    '1256': '8',
    '246': '9',
    '3456': '0',
    '235': '+',
    '2356': '=',
    '25': '÷',
    '35': '×',
  },
);

/// Andere Anführungszeichen, die wie ein vorhandenes geschrieben werden: am
/// Anfang und am Ende eines Zitats.
Map<String, (String, String)> quotesOf(SixDotsLanguage language) => switch (language.capital) {
      '6' => const {'„': ('“', '“')},
      _ when language.signs.containsKey('«') => const {
          '"': ('«', '»'),
          '“': ('«', '«'),
          '”': ('»', '»'),
          '‘': ('«', '«'),
          '’': ('»', '»'),
        },
      _ => const {'"': ('„', '“'), '”': ('“', '“')},
    };
