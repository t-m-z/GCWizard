/// Brainf**k mit anderen Befehlen.
///
/// Befehle nach https://esolangs.org/wiki/Trivial_brainfuck_substitution
/// (29.12.2026). Dort anders als in der alten App und hier berichtigt: German,
/// Ternary, ScreamCode, Fluffle Puff, UwU.
library;

import '../substitution/substitution.dart';

const _commands = '><+-.,[]';

/// Kein Wort ist der Anfang eines anderen: von links nach rechts eindeutig.
bool _prefixFree(Iterable<String> words) =>
    words.every((a) => words.every((b) => a == b || !b.startsWith(a)));

final class BrainfkVariant {
  const BrainfkVariant(
    this.words, {
    this.separator = '',
    this.caseSensitive = false,
    this.size,
    this.onlyMarks = false,
  });

  /// Die Befehle in der Reihenfolge `> < + - . , [ ]`.
  final List<String> words;

  /// Steht im erzeugten Programm zwischen den Befehlen.
  final String separator;
  final bool caseSensitive;

  /// Alle Befehle sind gleich lang: Andere Zeichen zählen nicht, und der Text
  /// wird in Stücke dieser Länge geteilt.
  final int? size;

  /// Nur Punkt, Fragezeichen und Ausrufezeichen zählen (Ook und Verwandte).
  final bool onlyMarks;

  String toBrainfk(String code) {
    if (onlyMarks) return shortOok.toBrainfk(code);
    if (!caseSensitive) code = code.toUpperCase();
    final signs = {
      for (final (i, word) in words.indexed)
        caseSensitive ? word : word.toUpperCase(): _commands[i],
    };
    if (size case final size?) {
      final known = signs.keys.join().split('').toSet();
      code = code.split('').where(known.contains).join();
      return [
        for (var i = 0; i + size <= code.length; i += size)
          signs[code.substring(i, i + size)] ?? '',
      ].join();
    }
    // Befehle dürfen Leerzeichen enthalten; ein Umbruch ist dasselbe.
    code = code.replaceAll(RegExp(r'\s+'), ' ');
    if (_prefixFree(signs.keys)) {
      return RegExp(signs.keys.map(RegExp.escape).join('|'))
          .allMatches(code)
          .map((match) => signs[match[0]])
          .join();
    }
    // Ohne Trennzeichen mehrdeutig: das längste Wort zuerst, im ganzen Text.
    // Ersetztes bekommt eigene Zeichen, damit Befehlszeichen im übrigen Text
    // nicht mitzählen.
    final marks = {
      for (final MapEntry(:key, :value) in signs.entries)
        key: String.fromCharCode(0xE000 + _commands.indexOf(value)),
    };
    return substitution(code, marks).codeUnits
        .where((unit) => unit >= 0xE000 && unit < 0xE008)
        .map((unit) => _commands[unit - 0xE000])
        .join();
  }

  String fromBrainfk(String code) => code
      .split('')
      .map((sign) => words[_commands.indexOf(sign)])
      .join(separator);
}

const shortOok = BrainfkVariant([
  '.?',
  '?.',
  '..',
  '!!',
  '!.',
  '.!',
  '!?',
  '?!',
], size: 2);

/// Hohoho! ist ein eigenes Tool und fehlt darum in der Auswahl.
const hohohoVariant = BrainfkVariant(
  [
    'HoHoho',
    'hoHoHo',
    'HoHoHo',
    'hohoho',
    'hoHoho',
    'HohoHo',
    'Hohoho',
    'hohoHo',
  ],
  caseSensitive: true,
  size: 6,
);

const brainfkVariants = <String, BrainfkVariant>{
  'aaa': BrainfkVariant(
    ['aAaA', 'AAaa', 'AAAA', 'AaAa', 'aaaa', 'aAaa', 'aaAA', 'aaaA'],
    caseSensitive: true,
    size: 4,
  ),
  'alphk': BrainfkVariant(['a', 'c', 'e', 'i', 'j', 'o', 'p', 's'], size: 1),
  'binaryfk': BrainfkVariant([
    '010',
    '011',
    '000',
    '001',
    '100',
    '101',
    '110',
    '111',
  ], size: 3),
  'blub': BrainfkVariant(
    [
      'Blub. Blub?',
      'Blub? Blub.',
      'Blub. Blub.',
      'Blub! Blub!',
      'Blub! Blub.',
      'Blub. Blub!',
      'Blub! Blub?',
      'Blub? Blub!',
    ],
    separator: ' ',
    onlyMarks: true,
  ),
  'btjzxgquartfrqifjlv': BrainfkVariant([
    'f',
    'rqi',
    'qua',
    'rtf',
    'lv',
    'j',
    'btj',
    'zxg',
  ], separator: ' '),
  'colonoscopy': BrainfkVariant([
    ';};',
    ';{;',
    ';;};',
    ';;{;',
    ';;;};',
    ';;;{;',
    '{{;',
    '}};',
  ], separator: ' '),
  'detailedfk': BrainfkVariant([
    'MOVE THE MEMORY POINTER ONE CELL TO THE RIGHT',
    'MOVE THE MEMORY POINTER ONE CELL TO THE LEFT',
    'INCREMENT THE CELL UNDER THE MEMORY POINTER BY ONE',
    'DECREMENT THE CELL UNDER THE MEMORY POINTER BY ONE',
    'PRINT THE CELL UNDER THE MEMORY POINTER\'S VALUE AS AN ASCII CHARACTER',
    'REPLACE THE CELL UNDER THE MEMORY POINTER\'S VALUE WITH THE ASCII CHARACTER CODE OF USER INPUT',
    'IF THE CELL UNDER THE MEMORY POINTER\'S VALUE IS ZERO INSTEAD OF READING THE NEXT COMMAND IN THE PROGRAM JUMP TO THE CORRESPONDING COMMAND EQUIVALENT TO THE ] COMMAND IN BRAINFUCK',
    'IF THE CELL UNDER THE MEMORY POINTER\'S VALUE IS NOT ZERO INSTEAD OF READING THE NEXT COMMAND IN THE PROGRAM JUMP TO THE CORRESPONDING COMMAND EQUIVALENT TO THE [ COMMAND IN BRAINFUCK',
  ], separator: '\n'),
  'exclamation_fk': BrainfkVariant([
    '!!!!!#',
    '!!!!!!#',
    '!!!!!!!#',
    '!!!!!!!!#',
    '!!!!!!!!!!#',
    '!!!!!!!!!#',
    '!!!!!!!!!!!#',
    '!!!!!!!!!!!!#',
  ], separator: ' '),
  'fkbees': BrainfkVariant(
    ['f', 'u', 'c', 'k', 'b', 'e', 'E', 's'],
    separator: ' ',
    caseSensitive: true,
    size: 1,
  ),
  'fluffle_puff': BrainfkVariant([
    'b',
    't',
    'bf',
    'pl',
    '!',
    '?',
    '*gasp*',
    '*pomf*',
  ], separator: ' '),
  'german': BrainfkVariant([
    'Rechts',
    'Links',
    'Addition',
    'Subtraktion',
    'Ausgabe',
    'Eingabe',
    'Schleifenanfang',
    'Schleifenende',
  ], separator: '\n'),
  'gibmerol': BrainfkVariant(['G', 'i', 'b', 'M', 'e', 'R', 'o', 'l'], size: 1),
  'htpf': BrainfkVariant(['>', '<', '=', '/', '"', '#', '&', ';'], size: 1),
  'k_on_fk': BrainfkVariant([
    'うんうんうん',
    'うんうんたん',
    'うんたんうん',
    'うんたんたん',
    'たんうんうん',
    'たんうんたん',
    'たんたんうん',
    'たんたんたん',
  ], separator: ' '),
  'kenny_speak': BrainfkVariant([
    'mmp',
    'mmm',
    'mpp',
    'pmm',
    'fmm',
    'fpm',
    'mmf',
    'mpf',
  ], size: 3),
  'mierda': BrainfkVariant([
    'Derecha',
    'Izquierda',
    'Mas',
    'Menos',
    'Decir',
    'Leer',
    'Iniciar Bucle',
    'Terminar Bucle',
  ], separator: ' '),
  'morsefk': BrainfkVariant([
    '.--',
    '--.',
    '..-',
    '-..',
    '-.-',
    '.-.',
    '---',
    '...',
  ], size: 3),
  'nagawooski': BrainfkVariant([
    'na',
    'ga',
    'woo',
    'ski',
    'an',
    'ag',
    'oow',
    'iks',
  ]),
  'nak': BrainfkVariant(
    [
      'Nak. Nak?',
      'Nak? Nak.',
      'Nak. Nak.',
      'Nak! Nak!',
      'Nak! Nak.',
      'Nak. Nak!',
      'Nak! Nak?',
      'Nak? Nak!',
    ],
    separator: ' ',
    onlyMarks: true,
  ),
  'omam': BrainfkVariant([
    'hold your horses now',
    'sleep until the sun goes down',
    'through the woods we ran',
    'deep into the mountain sound',
    'don\'t listen to a word i say',
    'the screams all sound the same',
    'though the truth may vary',
    'this ship will carry',
  ], separator: '\n'),
  'ook': BrainfkVariant(
    [
      'Ook. Ook?',
      'Ook? Ook.',
      'Ook. Ook.',
      'Ook! Ook!',
      'Ook! Ook.',
      'Ook. Ook!',
      'Ook! Ook?',
      'Ook? Ook!',
    ],
    separator: ' ',
    onlyMarks: true,
  ),
  'psscript': BrainfkVariant([
    '8=D',
    '8==D',
    '8===D',
    '8====D',
    '8=====D',
    '8======D',
    '8=======D',
    '8========D',
  ], separator: ' '),
  'pewlang': BrainfkVariant(
    ['pew', 'Pew', 'pEw', 'peW', 'PEw', 'pEW', 'PeW', 'PEW'],
    separator: ' ',
    caseSensitive: true,
    size: 3,
  ),
  'pikalang': BrainfkVariant([
    'pipi',
    'pichu',
    'pi',
    'ka',
    'pikachu',
    'pikapi',
    'pika',
    'chu',
  ], separator: ' '),
  'reversefk': BrainfkVariant([
    '<',
    '>',
    '-',
    '+',
    ',',
    '.',
    ']',
    '[',
  ], size: 1),
  'revolution_9': BrainfkVariant([
    'It\'s alright',
    'turn me on, dead man',
    'Number 9',
    'if you become naked',
    'The Beatles',
    'Paul is dead',
    'Revolution 1',
    'Revolution 9',
  ], separator: '\n'),
  'roadrunner': BrainfkVariant(
    ['meeP', 'Meep', 'mEEp', 'MeeP', 'MEEP', 'meep', 'mEEP', 'MEEp'],
    separator: ' ',
    caseSensitive: true,
    size: 4,
  ),
  'screamcode': BrainfkVariant([
    'AAAH',
    'AAAAGH',
    'FUCK',
    'SHIT',
    '!!!!!!',
    'WHAT?!',
    'OW',
    'OWIE',
  ], separator: ' '),
  'short_ook': shortOok,
  'ternary': BrainfkVariant([
    '01',
    '00',
    '11',
    '10',
    '21',
    '20',
    '02',
    '12',
  ], size: 2),
  'triplet': BrainfkVariant(
    ['001', '100', '111', '000', '010', '101', '110', '011'],
    separator: ' ',
    size: 3,
  ),
  'uwu': BrainfkVariant(
    ['OwO', '°w°', 'UwU', 'QwQ', '@w@', '>w<', '~w~', '¯w¯'],
    separator: ' ',
    size: 3,
  ),
  'wepmlrio': BrainfkVariant(['r', 'l', 'p', 'm', 'o', 'I', 'w', 'e'], size: 1),
  'zzz': BrainfkVariant([
    'zz',
    '-zz',
    'z',
    '-z',
    'zzz',
    '-zzz',
    'z+z',
    'z-z',
  ], separator: ' '),
};
