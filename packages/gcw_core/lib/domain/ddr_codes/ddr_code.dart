/// Codetafeln der DDR: Häufige Buchstaben sind eine Ziffer lang, alle anderen
/// zwei; Ziffern folgen nach einem Umschaltzeichen und werden verdoppelt oder
/// verdreifacht. Der Zahlentext wird danach mit einem Einmalschlüssel
/// überschlüsselt.
library;

import 'dart:math';

import '../../src/output.dart';
import '../text/text.dart';

/// Eine Codetafel.
final class DdrCode {
  const DdrCode({
    required this.letters,
    required this.fill,
    this.toDigits = '',
    this.toLetters = '',
    this.digitWidth = 0,
    this.marks = const {},
    this.readOnly = const {},
    this.words = const {},
    this.bookPrefix = '',
    this.book = const {},
    this.bookWords = const {},
    this.fillWhole = true,
  });

  /// Zeichen und Silben der Buchstabenstufe. `(` und `)` dürfen sich eine Zahl
  /// teilen.
  final Map<String, String> letters;

  /// Zeichen, die beim Verschlüsseln nur nach dem Umschalten vorkommen. Beim
  /// Entschlüsseln gelten sie in beiden Stufen.
  final Map<String, String> marks;

  /// Zahlen, die nur beim Entschlüsseln vorkommen oder dort anders heißen.
  final Map<String, String> readOnly;

  /// Ganze Wörter mit eigener Zahl in der Buchstabenstufe.
  final Map<String, String> words;

  /// Zeichen vor einer Zahl des Codebuchs; leer: kein Codebuch.
  final String bookPrefix;

  /// Wort → Zahl im Codebuch.
  final Map<String, String> book;

  /// Zahl → Eintrag im Codebuch.
  final Map<String, String> bookWords;

  /// Umschaltzeichen; leer: Die Tafel kennt keine Ziffern.
  final String toDigits;
  final String toLetters;

  /// So oft wird eine Ziffer wiederholt.
  final int digitWidth;

  /// Füllt die letzte Fünfergruppe.
  final String fill;

  /// [fill] nur als Ganzes anhängen. Sonst sind auch halbe Füllungen erlaubt.
  final bool fillWhole;

  bool get hasDigits => digitWidth > 0;
}

/// Bringt [input] mit [code] in Zahlen, ohne Schlüssel und Fünfergruppen.
/// Zeichen, die die Tafel nicht kennt, fallen weg.
String ddrEncode(String input, DdrCode code) {
  var text = _upper(input);
  if (!code.letters.containsKey('ß')) text = text.replaceAll('ß', 'SS');
  final out = StringBuffer();
  var digits = false;
  void letterStep() {
    if (digits) out.write(code.toLetters);
    digits = false;
  }

  final book = _byLength(code.book);
  final words = _byLength(code.words);
  final letters = _byLength(code.letters);
  var i = 0;
  while (i < text.length) {
    if (_wordAt(text, i, book) case final word?) {
      letterStep();
      out
        ..write(code.bookPrefix)
        ..write(code.book[word]);
      i += word.length;
      continue;
    }
    if (_wordAt(text, i, words) case final word?) {
      letterStep();
      out.write(code.words[word]);
      i += word.length;
      continue;
    }
    final char = text[i];
    final digit = code.hasDigits ? '0123456789'.indexOf(char) : -1;
    final mark = digit < 0 ? code.marks[char] : char * code.digitWidth;
    if (mark != null && (digits || digit >= 0 || code.letters[char] == null)) {
      if (!digits) out.write(code.toDigits);
      digits = true;
      out.write(mark);
      i++;
      continue;
    }
    final match = letters.where((key) => text.startsWith(key, i)).firstOrNull;
    if (match != null) {
      letterStep();
      out.write(code.letters[match]);
    }
    i += match?.length ?? 1;
  }

  if (code.fillWhole && digits && out.length % 5 != 0) letterStep();
  for (var n = 0; out.length % 5 != 0; n++) {
    out.write(code.fillWhole ? code.fill : code.fill[n % code.fill.length]);
  }
  return out.toString();
}

/// Liest die Ziffern in [input]. Was die Tafel nicht kennt, wird `□`.
String ddrDecode(String input, DdrCode code) {
  final marks = {for (final e in code.marks.entries) e.value: e.key};
  final letters = {
    ...marks,
    for (final e in code.letters.entries.toList().reversed) e.value: e.key,
    for (final e in code.words.entries) e.value: e.key,
    ...code.readOnly,
  };
  final digits = {
    ...marks,
    code.fill: ?letters[code.fill],
    for (var d = 0; d < 10 && code.hasDigits; d++) '$d' * code.digitWidth: '$d',
  };

  final out = StringBuffer();
  var digitStep = false;
  var open = false;
  var i = 0;
  while (i < input.length) {
    // Die längste Zahl ist ein Zeichen für das Codebuch mit drei Ziffern.
    final rest = input.substring(i, min(i + 4, input.length));
    if (!digitStep &&
        code.bookPrefix.isNotEmpty &&
        rest.startsWith(code.bookPrefix)) {
      final end = code.bookPrefix.length + 3;
      out.write(
        rest.length < end
            ? '□'
            : code.bookWords[rest.substring(code.bookPrefix.length, end)] ??
                  '□',
      );
      i += rest.length < end ? 1 : end;
      continue;
    }
    final table = digitStep ? digits : letters;
    final key = [
      for (var length = 3; length > 0; length--)
        if (length <= rest.length) rest.substring(0, length),
    ].where(table.containsKey).firstOrNull;
    if (key != null) {
      var char = table[key]!;
      // Beide Klammern teilen sich eine Zahl: abwechselnd auf und zu.
      if (code.letters['('] == key && code.letters[')'] == key ||
          code.marks['('] == key && code.marks[')'] == key) {
        open = !open;
        char = open ? '(' : ')';
      }
      out.write(char);
      i += key.length;
    } else if (code.hasDigits &&
        (rest.startsWith(code.toDigits) || rest.startsWith(code.toLetters))) {
      digitStep = code.toDigits == code.toLetters
          ? !digitStep
          : rest.startsWith(code.toDigits);
      i += 2;
    } else if (!code.fillWhole && code.fill.startsWith(rest)) {
      break;
    } else {
      out.write('□');
      i += digitStep ? code.digitWidth : 1;
    }
  }
  return out.toString().trim();
}

/// Verschlüsselt [input] mit [code], addiert [key] ziffernweise modulo 10 und
/// schreibt Fünfergruppen. Was über den Schlüssel hinausgeht, bleibt, wie es
/// ist.
String ddrEncrypt(String input, DdrCode code, String key) =>
    insertEveryNthCharacter(_addKey(ddrEncode(input, code), key, 1), 5, ' ');

/// Kehrt [ddrEncrypt] um.
String ddrDecrypt(String input, DdrCode code, String key) =>
    ddrDecode(_addKey(input.replaceAll(RegExp('[^0-9]'), ''), key, -1), code);

/// Ergebnis von [ddrEncrypt] oder [ddrDecrypt], mit Hinweis, wenn der Schlüssel
/// nicht für den ganzen Text reicht. Ein leerer zählt nicht als zu kurz.
TextOutput ddrOutput(
  String input,
  DdrCode code,
  String key, {
  required bool decrypt,
}) {
  final text = (decrypt ? ddrDecrypt : ddrEncrypt)(input, code, key);
  final pad = _digitCount(key);
  return TextOutput(
    text,
    noticeKey: pad > 0 && _digitCount(decrypt ? input : text) > pad
        ? 'crypto.key_too_short'
        : null,
  );
}

int _digitCount(String text) => RegExp('[0-9]').allMatches(text).length;

String _addKey(String digits, String key, int sign) {
  final pad = key.replaceAll(RegExp('[^0-9]'), '');
  return [
    for (var i = 0; i < digits.length; i++)
      i < pad.length
          ? '${(int.parse(digits[i]) + sign * int.parse(pad[i])) % 10}'
          : digits[i],
  ].join();
}

/// Großbuchstaben; ß bleibt, weil es eine eigene Zahl hat.
String _upper(String input) =>
    input.replaceAll('ẞ', 'ß').split('ß').map((s) => s.toUpperCase()).join('ß');

List<String> _byLength(Map<String, String> map) =>
    map.keys.toList()..sort((a, b) => b.length - a.length);

/// Das längste Wort aus [words] an der Stelle [i]. Ausdrücke aus mehreren
/// Wörtern müssen mit einem ganzen Wort enden.
String? _wordAt(String text, int i, List<String> words) {
  for (final word in words) {
    if (!text.startsWith(word, i)) continue;
    final end = i + word.length;
    if (!word.contains(' ') ||
        end == text.length ||
        !RegExp('[A-ZÄÖÜß]').hasMatch(text[end])) {
      return word;
    }
  }
  return null;
}
