/// Zusammengesetzte Zahlwörter lesen und schreiben (ARC-027).
///
/// Alle Funktionen lesen Text in der Form von [foldNumeralWord].
library;

import '../text/text.dart';
import 'numeral_words.dart';

/// Kleinbuchstaben ohne Akzente und Apostrophe, Umlaute als zwei Buchstaben.
String foldNumeralWord(String text) =>
    removeAccents(text.toLowerCase()).replaceAll(RegExp("['’ʼ`´]"), '');

/// Die Wörter einer Sprache nach [foldNumeralWord], mit Wort und Wert.
Map<String, (String, String)> foldedNumeralWords(String language) =>
    _folded[language] ??= {
      for (final (word, value) in numeralWords[language]!)
        foldNumeralWord(word): (word, value),
      // Falsch, aber häufig.
      if (language == 'english') 'fourty': ('forty', '40'),
    };

final _folded = <String, Map<String, (String, String)>>{};

/// Sprachen, in denen ein Zahlwort aus mehreren Wörtern ohne eigenen Eintrag
/// bestehen kann.
const spacedNumeralLanguages = {
  'english',
  'esperanto',
  'klingon',
  'maori',
  'romanian',
  'solresol',
  'volapuk',
};

/// Zahl zu einem zusammengesetzten Zahlwort oder `null`.
BigInt? readCompoundNumeral(String text, String language) {
  if (language == 'shadok') return _readShadok(text);
  final value = switch (language) {
    'minion' => _readMinion(text),
    'klingon' => _readKlingon(text),
    'navi' => _readNavi(text),
    'romanian' => _readRomanian(text),
    'maori' => _readMaori(text),
    _ => switch (_grammars[language]) {
      null => null,
      final grammar => _Reader(language, grammar).read(text),
    },
  };
  return value == null ? null : BigInt.from(value);
}

// --- Deutsch, Englisch, Esperanto, Solresol, Volapük

/// Was zwischen den Teilen stehen darf. Leerzeichen sind nur erlaubt, wo sie
/// nicht zwei einzelne Zahlen trennen könnten: „fifty one“ bleibt 50 und 1.
typedef _Grammar = ({
  String hundred,
  String beforeHundred,
  String afterHundred,
  String thousand,
  String beforeThousand,
  String afterThousand,
  String afterTen,
  Map<String, int> one,
});

const Map<String, _Grammar> _grammars = {
  'german': (
    hundred: 'hundert',
    beforeHundred: '',
    afterHundred: '(und)?',
    thousand: 'tausend',
    beforeThousand: '',
    afterThousand: '(und)?',
    afterTen: '',
    one: {'ein': 1},
  ),
  'english': (
    hundred: 'hundred',
    beforeHundred: ' ?',
    afterHundred: '( and )?',
    thousand: 'thousand',
    beforeThousand: ' ?',
    afterThousand: '( and )?',
    afterTen: '-?',
    one: {'a': 1},
  ),
  'esperanto': (
    hundred: 'cent',
    beforeHundred: '',
    afterHundred: ' ?',
    thousand: 'mil',
    beforeThousand: ' ?',
    afterThousand: ' ?',
    afterTen: ' ?',
    one: {},
  ),
  'solresol': (
    hundred: 'farere',
    beforeHundred: ' ?',
    afterHundred: ' ?',
    thousand: 'famimi',
    beforeThousand: ' ?',
    afterThousand: ' ?',
    afterTen: ' ?',
    one: {},
  ),
  'volapuk': (
    hundred: 'tum',
    beforeHundred: '',
    afterHundred: '',
    thousand: 'mil',
    beforeThousand: '',
    afterThousand: ' ?',
    afterTen: '',
    one: {},
  ),
};

final class _Reader {
  final String language;
  final _Grammar grammar;
  final Map<String, (String, String)> words;

  _Reader(this.language, this.grammar) : words = foldedNumeralWords(language);

  int? read(String text) {
    if (language == 'german') text = _cardinal(text);
    return _split(
          text,
          grammar.thousand,
          1000,
          grammar.beforeThousand,
          grammar.afterThousand,
          _below1000,
        ) ??
        _below1000(text);
  }

  /// „zehnte“ → „zehn“, „zwanzigster“ → „zwanzig“.
  static String _cardinal(String text) => text.replaceFirstMapped(
    RegExp(r'(zehn|(zig|ssig|hundert|tausend)s)te[nrsm]?$'),
    (match) => match[2] ?? match[1]!,
  );

  int? _below1000(String text) =>
      _split(
        text,
        grammar.hundred,
        100,
        grammar.beforeHundred,
        grammar.afterHundred,
        _below100,
      ) ??
      _below100(text);

  int? _split(
    String text,
    String unit,
    int factor,
    String before,
    String after,
    int? Function(String) part,
  ) {
    for (final match in unit.allMatches(text)) {
      final left = text
          .substring(0, match.start)
          .replaceFirst(RegExp('$before\$'), '');
      final right = text
          .substring(match.end)
          .replaceFirst(RegExp('^$after'), '');
      if (left.isEmpty && match.start > 0) continue;
      final most = left.isEmpty ? 1 : grammar.one[left] ?? part(left);
      final rest = right.isEmpty && match.end == text.length ? 0 : part(right);
      if (most != null && most > 0 && rest != null) {
        return most * factor + rest;
      }
    }
    return null;
  }

  int? _below100(String text) {
    final known = _word(text);
    if (known != null) return known;
    for (var i = 1; i < text.length; i++) {
      final left = text.substring(0, i);
      if (language == 'german') {
        final unit = left == 'ein' ? 1 : _word(left);
        if (unit == null || unit < 1 || unit > 9) continue;
        if (!text.startsWith('und', i)) continue;
        final tens = _word(text.substring(i + 3));
        if (tens != null && tens >= 20 && tens % 10 == 0) return tens + unit;
        continue;
      }
      final tens = _word(left);
      if (tens == null || tens < 10 || tens % 10 != 0) continue;
      final unit = _word(
        text.substring(i).replaceFirst(RegExp('^${grammar.afterTen}'), ''),
      );
      if (unit == null || unit < 1) continue;
      // Solresol zählt ab 60 und 80 bis 19 weiter.
      final teens = language == 'solresol' && (tens == 60 || tens == 80);
      if (unit <= (teens ? 19 : 9)) return tens + unit;
    }
    return null;
  }

  int? _word(String text) => switch (words[text]) {
    (_, final value) => switch (int.tryParse(value)) {
      final number? when number < 100 => number,
      _ => null,
    },
    null => null,
  };
}

// --- Shadok und Minions

const _shadok = {'ga': '0', 'bu': '1', 'zo': '2', 'meu': '3'};

BigInt? _readShadok(String text) => RegExp(r'^(ga|bu|zo|meu)+$').hasMatch(text)
    ? BigInt.parse(
        text.replaceAllMapped(
          RegExp('ga|bu|zo|meu'),
          (match) => _shadok[match[0]]!,
        ),
        radix: 4,
      )
    : null;

int? _readMinion(String text) => RegExp(r'^(hana|dul|sae)+$').hasMatch(text)
    ? RegExp('hana|dul|sae')
          .allMatches(text)
          .fold<int>(
            0,
            (sum, match) =>
                sum +
                switch (match[0]) {
                  'hana' => 1,
                  'dul' => 2,
                  _ => 3,
                },
          )
    : null;

// --- Klingonisch

const _klingonDigits = [
  'pagh',
  "wa'",
  "cha'",
  'wej',
  'loS',
  'vagh',
  'jav',
  'Soch',
  'chorgh',
  'Hut',
];
const _klingonUnits = [
  (1000000000, 'Saghan'),
  (1000000, "'uy'"),
  (100000, 'bIp'),
  (10000, 'netlh'),
  (1000, 'SaD'),
  (100, 'vatlh'),
  (10, 'maH'),
];

final _klingonPart = RegExp(
  '^(${_klingonDigits.map(foldNumeralWord).join('|')})'
  r'(bip|netlh|sad|sanid|vatlh|mah)?[ -]?',
);

int? _readKlingon(String text) {
  if (text.endsWith(' dop')) {
    final value = _readKlingon(text.substring(0, text.length - 4));
    return value == null ? null : -value;
  }
  // Vor „'uy'“ und „Saghan“ steht eine ganze Zahl, sonst eine Ziffer.
  for (final (factor, word) in _klingonUnits.take(2)) {
    final unit = foldNumeralWord(word);
    final at = text.indexOf(unit);
    if (at <= 0) continue;
    final most = _readKlingon(text.substring(0, at).trimRight());
    final right = text.substring(at + unit.length).trimLeft();
    final rest = right.isEmpty ? 0 : _readKlingon(right);
    if (most == null || rest == null || most >= 1000000 || rest >= factor) {
      return null;
    }
    return most * factor + rest;
  }
  var sum = 0;
  var last = 1000000;
  while (text.isNotEmpty) {
    final match = _klingonPart.firstMatch(text);
    if (match == null) return null;
    final unit = switch (match[2]) {
      null => 1,
      'sanid' => 1000,
      final name =>
        _klingonUnits.firstWhere((unit) => foldNumeralWord(unit.$2) == name).$1,
    };
    if (unit >= last) return null;
    sum +=
        unit *
        _klingonDigits.indexWhere(
          (digit) => foldNumeralWord(digit) == match[1],
        );
    last = unit;
    final rest = text.substring(match.end);
    // Ein Trennzeichen am Ende gehört nicht zur Zahl.
    if (rest.isEmpty && RegExp(r'[ -]$').hasMatch(text)) return null;
    text = rest;
  }
  return last == 1000000 ? null : sum;
}

String _writeKlingon(int number) {
  if (number < 0) return '${_writeKlingon(-number)} Dop';
  if (number < 10) return _klingonDigits[number];
  final parts = <String>[];
  var rest = number;
  for (final (factor, unit) in _klingonUnits) {
    final digit = rest ~/ factor;
    if (digit == 0) continue;
    parts.add(
      factor >= 1000000
          ? '${_writeKlingon(digit)}${digit < 10 ? '' : ' '}$unit'
          : '${_klingonDigits[digit]}$unit',
    );
    rest %= factor;
  }
  if (rest > 0) parts.add(_klingonDigits[rest]);
  return parts.join(' ');
}

// --- Na'vi, ein Achtersystem

const _naviWords = [
  'kew',
  "'aw",
  'mune',
  'pxey',
  'tsìng',
  'mrr',
  'pukap',
  'kinä',
];
const _naviPrefixes = ['', '', 'me', 'pxe', 'tsì', 'mrr', 'pu', 'ki'];
const _naviEndings = ['', 'aw', 'mun', 'pey', 'sìng', 'mrr', 'fu', 'hin'];

/// Das `m` und das `l` am Ende eines Teils fallen vor Konsonanten weg.
final _naviNumber = () {
  final prefix = '(${_naviPrefixes.skip(2).map(foldNumeralWord).join('|')})?';
  final ending = _naviEndings.skip(1).map(foldNumeralWord).join('|');
  return RegExp(
    '^(?:$prefix(zazam?))?(?:$prefix(vozam?))?'
    '(?:$prefix(zam?))?(?:$prefix(vol?))?($ending)?\$',
  );
}();

int? _readNavi(String text) {
  final match = _naviNumber.firstMatch(text);
  if (match == null || text.isEmpty) return null;
  // Endungen wie „fu“ sind allein keine Zahl.
  if ([2, 4, 6, 8].every((group) => match[group] == null)) return null;
  // „za“ und „vo“ allein auch nicht.
  if (RegExp(r'(^|[^z])(za|vo|zaza|voza)$').hasMatch(text)) return null;
  var number = 0;
  for (var i = 1; i <= 7; i += 2) {
    final digit = match[i + 1] == null
        ? 0
        : match[i] == null
        ? 1
        : _naviPrefixes.indexWhere((p) => foldNumeralWord(p) == match[i]);
    number = number * 8 + digit;
  }
  final ending = match[9] == null
      ? 0
      : _naviEndings.indexWhere((e) => foldNumeralWord(e) == match[9]);
  return number * 8 + ending;
}

String _writeNavi(int number) {
  if (number < 8) return _naviWords[number];
  final digits = [for (var i = 4; i >= 0; i--) (number >> (3 * i)) & 7];
  final parts = [
    for (final (i, unit) in const ['zazam', 'vozam', 'zam', 'vol'].indexed)
      if (digits[i] > 0) '${_naviPrefixes[digits[i]]}$unit',
    if (digits[4] > 0) _naviEndings[digits[4]],
  ];
  final word = StringBuffer();
  for (final (i, part) in parts.indexed) {
    final next = i + 1 < parts.length ? parts[i + 1] : '';
    final shorten = part.endsWith('vol')
        ? next.isNotEmpty && next != 'aw'
        : part.endsWith('zam') && RegExp('^[kpstvm]').hasMatch(next);
    word.write(shorten ? part.substring(0, part.length - 1) : part);
  }
  return '$word';
}

// --- Rumänisch

const _romanianOnes = [
  '',
  'unu',
  'doi',
  'trei',
  'patru',
  'cinci',
  'şase',
  'şapte',
  'opt',
  'nouă',
  'zece',
  'unsprezece',
  'doisprezece',
  'treisprezece',
  'paisprezece',
  'cincisprezece',
  'şaisprezece',
  'şaptesprezece',
  'optsprezece',
  'nouăsprezece',
];
const _romanianTens = [
  '',
  '',
  'douăzeci',
  'treizeci',
  'patruzeci',
  'cincizeci',
  'şaizeci',
  'şaptezeci',
  'optzeci',
  'nouăzeci',
];

/// Vor „mii“ und „sute“ stehen die weiblichen Formen.
String _romanianBelow1000(int number, {required bool feminine}) {
  String one(int value) => feminine && value == 1
      ? 'una'
      : feminine && value == 2
      ? 'două'
      : _romanianOnes[value];
  final hundreds = number ~/ 100;
  final rest = number % 100;
  return [
    if (hundreds == 1) 'o sută',
    if (hundreds > 1)
      '${hundreds == 2 ? 'două' : _romanianOnes[hundreds]} sute',
    if (rest > 0 && rest < 20) one(rest),
    if (rest >= 20)
      '${_romanianTens[rest ~/ 10]}'
          '${rest % 10 == 0 ? '' : ' şi ${one(rest % 10)}'}',
  ].join(' ');
}

String _writeRomanian(int number) {
  if (number == 0) return 'zero';
  final thousands = number ~/ 1000;
  final rest = number % 1000;
  final de = thousands % 100 >= 20 || thousands % 100 == 0 ? ' de' : '';
  return [
    if (thousands == 1) 'o mie',
    if (thousands > 1)
      '${_romanianBelow1000(thousands, feminine: true)}$de mii',
    if (rest > 0) _romanianBelow1000(rest, feminine: false),
  ].join(' ');
}

final _romanianNumbers = () {
  final numbers = <String, int>{};
  for (var i = 1; i < 1000; i++) {
    for (final feminine in [false, true]) {
      numbers[foldNumeralWord(_romanianBelow1000(i, feminine: feminine))
              .replaceAll(' ', '')] =
          i;
    }
  }
  return numbers;
}();

int? _readRomanian(String text) {
  final compact = text.replaceAll(RegExp('[ -]'), '');
  final match = RegExp(r'^(?:(oh?mie)|(.+?)(?:de)?mii)?(.*)$')
      .firstMatch(compact)!;
  final thousands = match[1] != null
      ? 1
      : match[2] == null
      ? 0
      : _romanianNumbers[match[2]];
  final rest = match[3]!.isEmpty ? 0 : _romanianNumbers[match[3]];
  if (thousands == null || rest == null || thousands + rest == 0) return null;
  return thousands * 1000 + rest;
}

// --- Maori

const _maoriOnes = [
  'kore',
  'tahi',
  'rua',
  'toru',
  'wha',
  'rima',
  'ono',
  'whitu',
  'waru',
  'iwa',
];
const _maoriUnits = [
  (1000000000, 'piriona'),
  (1000000, 'miriona'),
  (1000, 'mano'),
];

String _writeMaori(int number) {
  if (number == 0) return 'kore';
  final parts = <String>[];
  for (final (factor, unit) in _maoriUnits) {
    final count = number ~/ factor;
    if (count == 0) continue;
    parts.add('${count == 1 ? 'kotahi' : _maoriBelow1000(count)} $unit');
    number %= factor;
  }
  if (number > 0) parts.add(_maoriBelow1000(number));
  return parts.join(' ');
}

String _maoriBelow1000(int number) {
  final hundreds = number ~/ 100;
  final tens = number % 100 ~/ 10;
  final ones = number % 10;
  return [
    if (hundreds > 0) '${hundreds == 1 ? 'kotahi' : _maoriOnes[hundreds]} rau',
    if (tens == 1) 'tekau',
    if (tens > 1) '${_maoriOnes[tens]} tekau',
    if (ones > 0) '${tens > 0 ? 'ma ' : ''}${_maoriOnes[ones]}',
  ].join(' ');
}

final _maoriPart = () {
  final one = '(${['kotahi', ..._maoriOnes.skip(1)].join('|')})';
  return RegExp(
    '^(?:$one?(rau))?(?:$one?(tekau)(?:ma(?:kore|$one))?|(?:ma)?$one)?\$',
  );
}();

int? _readMaori(String text) {
  var rest = text.replaceAll(RegExp('[ -]'), '');
  if (rest.isEmpty) return null;
  var sum = 0;
  for (final (factor, unit) in _maoriUnits) {
    final at = rest.indexOf(unit);
    if (at < 0) continue;
    final count = at == 0 ? 1 : _readMaoriPart(rest.substring(0, at));
    if (count == null) return null;
    sum += count * factor;
    rest = rest.substring(at + unit.length);
  }
  if (rest.isEmpty) return sum;
  final last = _readMaoriPart(rest);
  return last == null ? null : sum + last;
}

int? _readMaoriPart(String text) {
  final match = _maoriPart.firstMatch(text);
  if (match == null || text.isEmpty) return null;
  int one(String? word) =>
      word == null || word == 'kotahi' ? 1 : _maoriOnes.indexOf(word);
  final ones = match[5] ?? match[6];
  return (match[2] == null ? 0 : one(match[1]) * 100) +
      (match[4] == null ? 0 : one(match[3]) * 10) +
      (ones == null ? 0 : one(ones));
}

// --- Umrechner

/// Sprachen, für die es zu jeder Zahl im Bereich das Zahlwort gibt.
const Map<String, (int, int)> numeralWordRanges = {
  'klingon': (-999999999999999, 999999999999999),
  'maori': (0, 9999999),
  'minion': (1, 100),
  'navi': (0, 32767),
  'romanian': (0, 999999),
  'shadok': (0, 999999999999999),
};

/// Zahlwort zu [number], das in [numeralWordRanges] liegen muss.
String writeNumeralWord(int number, String language) => switch (language) {
  'klingon' => _writeKlingon(number),
  'maori' => _writeMaori(number),
  'minion' => 'SAE' * (number ~/ 3) + const ['', 'HANA', 'DUL'][number % 3],
  'navi' => _writeNavi(number),
  'romanian' => _writeRomanian(number),
  _ =>
    BigInt.from(number)
        .toRadixString(4)
        .split('')
        .map((digit) => const ['GA', 'BU', 'ZO', 'MEU'][int.parse(digit)])
        .join(),
};

/// Zahl zu einem Zahlwort oder `null`.
BigInt? readNumeralWord(String text, String language) {
  final folded = foldNumeralWord(text).trim().replaceAll(RegExp(r'\s+'), ' ');
  final (_, value) = foldedNumeralWords(language)[folded] ?? ('', '');
  return BigInt.tryParse(value) ?? readCompoundNumeral(folded, language);
}
