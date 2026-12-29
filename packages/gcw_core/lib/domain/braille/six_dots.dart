/// Schreiben und Lesen der Brailleschrift mit sechs Punkten.
library;

import '../optical_telegraphs/display_code.dart';
import 'braille_language.dart';

/// Nur Buchstaben und Ziffern, ohne Zahl- und Großschreibzeichen.
List<String> encodeSimpleBraille(String text) => [
  for (final char in text.toLowerCase().split(''))
    ?(char.trim().isEmpty ? '' : brailleLetters[char] ?? brailleDigits[char]),
];

/// Liest jede Zelle für sich, als Buchstaben oder als Ziffern.
String decodeSimpleBraille(List<String> cells, {required bool digits}) => [
  for (final cell in cells)
    cell.isEmpty
        ? ' '
        : (digits ? _digitOf : _letterOf)[cell] ?? unknownDisplay,
].join();

/// Liest Buchstaben, nach dem Zahlzeichen Ziffern.
String decodeMixedBraille(List<String> cells) {
  final text = StringBuffer();
  var number = false;
  for (final cell in cells) {
    if (cell == brailleNumberSign) {
      number = true;
      continue;
    }
    number = number && _digitOf.containsKey(cell);
    text.write(
      cell.isEmpty
          ? ' '
          : (number ? _digitOf : _letterOf)[cell] ?? unknownDisplay,
    );
  }
  return '$text';
}

final _digitOf = {for (final e in brailleDigits.entries) e.value: e.key};
final _letterOf = {for (final e in brailleLetters.entries) e.value: e.key};

/// Schreibt [text]; was die Sprache nicht kennt, entfällt.
List<String> encodeBraille(String text, BrailleLanguage language) =>
    _Encoder(language).encode(text);

String decodeBraille(List<String> cells, BrailleLanguage language) =>
    _Decoder(language).decode(cells);

final class _Encoder {
  final BrailleLanguage language;
  final Map<String, String> letters;
  final Map<String, (String, String)> quotes;
  final Map<String, String> antoineCells;
  final List<String> _cells = [];
  final Set<String> _openQuotes = {};
  late final List<String> _longestFirst = [
    ...language.letters.keys,
    ...language.middle.keys,
    ...brailleLetters.keys,
  ]..sort((a, b) => b.length.compareTo(a.length));

  bool _number = false, _capitals = false, _antoine = false;

  _Encoder(this.language)
    : letters = {...brailleLetters, ...language.letters, ...language.middle},
      quotes = quotesOf(language),
      antoineCells = {for (final e in language.antoine.entries) e.value: e.key};

  List<String> encode(String text) {
    for (var i = 0; i < text.length;) {
      final char = text[i];
      if (char.trim().isEmpty) {
        _cells.add('');
        _number = _capitals = _antoine = false;
        i++;
      } else if (brailleDigits[char] case final digit?) {
        _digit(char, digit);
        i++;
      } else if (_letterAt(text, i) case final letter?) {
        _letter(text, i, letter);
        i += letter.length;
      } else {
        _sign(text, i);
        i++;
      }
    }
    return _cells;
  }

  void _digit(String char, String cell) {
    if (_antoine) {
      _cells.add(antoineCells[char]!);
      return;
    }
    if (!_number) _cells.add(brailleNumberSign);
    _number = true;
    _cells.add(cell);
  }

  /// Buchstabe oder Kürzung ab [i], klein geschrieben. Innerhalb einer Kürzung
  /// darf nur der erste Buchstabe groß sein.
  String? _letterAt(String text, int i) {
    final rest = text[i].toLowerCase() + text.substring(i + 1);
    return _longestFirst
        .where((letter) => rest.startsWith(letter))
        .where(
          (letter) =>
              !language.middle.containsKey(letter) ||
              (_isLetter(text, i - 1) &&
                  _isLetter(text, i) &&
                  _isLetter(text, i + letter.length)),
        )
        .firstOrNull;
  }

  bool _isLetter(String text, int i) =>
      i >= 0 && i < text.length && letters.containsKey(text[i]);

  bool _isCapital(String text, int i) =>
      i < text.length &&
      text[i] != text[i].toLowerCase() &&
      letters.containsKey(text[i].toLowerCase());

  void _letter(String text, int i, String letter) {
    final cell = letters[letter]!;
    if (_isCapital(text, i)) {
      _antoineEnd();
      final one =
          language.capitals == BrailleCapitals.doubled ||
          letter.length > 1 ||
          _isLetter(text, i + 1);
      _cells.add(one ? language.capital : '45');
      _capitals = !one;
    } else if (_capitals || (_number && _digitOf.containsKey(cell))) {
      _cells.add(language.numberEnd);
      _capitals = false;
    } else if (language.antoine.containsKey(cell)) {
      _antoineEnd();
    }
    _number = false;
    _cells.add(cell);
  }

  void _antoineEnd() {
    if (_antoine) _cells.add(language.numberEnd);
    _antoine = false;
  }

  void _sign(String text, int i) {
    var char = text[i];
    if (quotes[char] case (final start, final end)?) {
      char = _openQuotes.remove(char) ? end : start;
      if (char == start && start != end) _openQuotes.add(text[i]);
    }
    if (_antoine && antoineCells.containsKey(char)) {
      _cells.add(antoineCells[char]!);
      return;
    }
    final cells = language.signs[char];
    if (cells == null) return;
    final operator = antoineCells.containsKey(char);
    if (_antoine && !_inAntoine(text, i)) _antoineEnd();
    _cells.addAll(cells.split(' '));
    if (operator) _antoine = true;
    _number =
        _number && language.inNumbers.contains(char) && _numberGoesOn(text, i);
  }

  /// Komma und Punkt stehen auch in der Notation Antoine.
  bool _inAntoine(String text, int i) =>
      text[i] != ':' && language.inNumbers.contains(text[i]);

  /// Steht nach dem Satzzeichen bei [i] etwas, das wie eine Ziffer aussieht?
  bool _numberGoesOn(String text, int i) {
    if (i + 1 >= text.length) return false;
    if (brailleDigits.containsKey(text[i + 1])) return true;
    if (_isCapital(text, i + 1)) return false;
    return _digitOf.containsKey(letters[_letterAt(text, i + 1)]);
  }
}

final class _Decoder {
  final BrailleLanguage language;

  /// Bedeutungen einer Zelle als Buchstabe oder Kürzung.
  final Map<String, String> letters;
  final Map<String, String> middle;

  /// Bedeutungen einer oder mehrerer Zellen als Satz- oder Sonderzeichen.
  final Map<String, String> signs;
  final Set<String> _openTwins = {};

  _Decoder(this.language)
    : letters = {
        ..._letterOf,
        for (final e in language.letters.entries) e.value: e.key,
      },
      middle = {for (final e in language.middle.entries) e.value: e.key},
      signs = {
        ...language.alsoRead,
        for (final e in language.signs.entries) e.value: e.key,
      };

  String decode(List<String> cells) {
    final text = StringBuffer();
    var number = false, antoine = false, afterLetter = false;
    var one = false, word = false, passage = false;

    String at(int i) => i >= 0 && i < cells.length ? cells[i] : '';

    void letter(String value) {
      text.write(
        word || passage
            ? _upper(value)
            : one
            ? _upper(value[0]) + value.substring(1)
            : value,
      );
      one = false;
      afterLetter = true;
    }

    for (var i = 0; i < cells.length; i++) {
      final cell = cells[i], next = at(i + 1);
      final wasLetter = afterLetter;
      afterLetter = false;
      if (cell.isEmpty) {
        text.write(' ');
        number = antoine = one = word = false;
        continue;
      }
      if (number) {
        if (_digitOf[cell] case final digit?) {
          text.write(digit);
          continue;
        }
        final sign = signs[cell];
        if (sign != null &&
            language.inNumbers.contains(sign) &&
            (_digitOf.containsKey(next) ||
                next == language.numberEnd &&
                    _digitOf.containsKey(at(i + 2)))) {
          text.write(sign);
          continue;
        }
        number = false;
        if (cell == language.numberEnd && letters.containsKey(next)) {
          word = false;
          continue;
        }
      }
      if (antoine) {
        if (language.antoine[cell] case final sign?) {
          text.write(sign);
          continue;
        }
        if (cell == language.numberEnd) {
          antoine = false;
          continue;
        }
      }
      if (_signAt(cells, i) case (final sign, final length)?) {
        text.write(_twin(sign));
        antoine = cell == antoineSign && language.antoine.containsValue(sign);
        i += length - 1;
        continue;
      }
      if (cell == brailleNumberSign) {
        number = true;
        continue;
      }
      if (cell == antoineSign && language.antoine.containsKey(next)) {
        antoine = true;
        continue;
      }
      if ((word || passage) && cell == '6' && next == '3') {
        word = passage = false;
        i++;
        continue;
      }
      if (language.capitals == BrailleCapitals.german) {
        if (cell == '45') {
          passage = passage || next == '45';
          word = true;
          if (next == '45') i++;
          continue;
        }
        if (cell == '46') {
          one = true;
          word = false;
          continue;
        }
        if (cell == '6' && word && letters.containsKey(next)) {
          word = false;
          continue;
        }
      } else if (cell == language.capital) {
        var count = 1;
        while (at(i + 1) == cell && count < 3) {
          count++;
          i++;
        }
        one = count == 1;
        word = count == 2 || word;
        passage = count == 3 || passage;
        continue;
      }
      if (middle[cell] case final value?
          when wasLetter && letters.containsKey(next)) {
        letter(value);
        continue;
      }
      final value = letters[cell], sign = signs[cell];
      if (value != null && !(sign == '§' && _isParagraph(cells, i))) {
        letter(value);
      } else {
        text.write(sign == null ? unknownDisplay : _twin(sign));
      }
    }
    return '$text';
  }

  /// `ie` und `§` sind dieselbe Zelle; `§` steht allein vor einer Zahl.
  bool _isParagraph(List<String> cells, int i) {
    bool free(int i) =>
        i < 0 || i >= cells.length || const {'', '346'}.contains(cells[i]);
    return free(i - 1) && (free(i + 1) || cells[i + 1] == brailleNumberSign);
  }

  /// Das längste Zeichen aus mehreren Zellen ab [i].
  (String, int)? _signAt(List<String> cells, int i) {
    for (var length = 4; length > 1; length--) {
      if (i + length > cells.length) continue;
      final sign = signs[cells.sublist(i, i + length).join(' ')];
      if (sign != null) return (sign, length);
    }
    return null;
  }

  String _twin(String sign) {
    final pair = language.twins
        .where((pair) => pair.contains(sign))
        .firstOrNull;
    if (pair == null) return sign;
    if (_openTwins.remove(pair)) return pair[1];
    _openTwins.add(pair);
    return pair[0];
  }

  static String _upper(String text) =>
      text.split('').map((c) => c == 'ß' ? c : c.toUpperCase()).join();
}
