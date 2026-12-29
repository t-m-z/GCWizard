/// Fernschreiber: Text in Codes und zurück (ARC-027).
library;

import '../text/text.dart';
import 'codes.dart';

const _ascii = 'ia5';

/// Codes von [text]. Zeichen ohne Code fallen weg.
List<int> encodeTeletypewriter(String text, String name) {
  if (name == _ascii) return text.codeUnits.where((c) => c < 128).toList();
  final code = teletypewriterCodes[name]!;
  final pages = _pages(code);
  final out = <int>[];
  var page = pages.first;
  var space = false;
  for (final rune in _prepare(text, code).runes) {
    final char = String.fromCharCode(rune);
    if (code.shiftIsSpace && char == ' ') {
      space = true;
      continue;
    }
    final next = [page, ...pages].where((p) => p.codes.containsKey(char));
    if (next.isEmpty) continue;
    // Der Umschaltcode auf eine andere Seite ist zugleich das Leerzeichen.
    if ((space || next.first != page) && next.first.shift != null) {
      out.add(next.first.shift!);
    }
    space = false;
    page = next.first;
    out.add(page.codes[char]!);
  }
  return out;
}

/// Text zu [values]. Unbekannte Codes fallen weg. Mit [figuresOnly] gilt
/// durchgehend die Ziffernseite, Umschaltcodes zählen nicht.
String decodeTeletypewriter(
  Iterable<int> values,
  String name, {
  bool figuresOnly = false,
}) {
  if (name == _ascii) {
    return String.fromCharCodes(values.where((c) => c < 128));
  }
  final code = teletypewriterCodes[name]!;
  if (figuresOnly && code.figures.isNotEmpty) {
    final chars = {
      for (final MapEntry(:key, :value) in code.figures.entries) value: key,
    };
    return [for (final value in values) ?chars[value]].join();
  }
  final pages = [
    for (final (:codes, :shift) in _pages(code))
      (
        chars: {for (final MapEntry(:key, :value) in codes.entries) value: key},
        shift: shift,
      ),
  ];
  final out = StringBuffer();
  var page = pages.first;
  for (final value in values) {
    final next = pages.where((p) => p.shift == value).firstOrNull;
    if (next == null) {
      out.write(page.chars[value] ?? code.alsoDecodes[value] ?? '');
      continue;
    }
    page = next;
    // Ziffern am Anfang beginnen mit einem Umschaltcode ohne Leerzeichen.
    if (code.shiftIsSpace && !(out.isEmpty && value == code.toFigures)) {
      out.write(' ');
    }
  }
  return out.toString();
}

/// Alle Zahlen in [text]; was dazwischen steht, trennt sie.
List<int> parseTeletypewriterCodes(String text, {required bool binary}) => [
  for (final match in RegExp(binary ? '[01]+' : '[0-9]+').allMatches(text))
    ?int.tryParse(match[0]!, radix: binary ? 2 : 10),
];

/// [values] mit Leerzeichen dazwischen, binär in der Breite des Codes.
String formatTeletypewriterCodes(
  List<int> values,
  String name, {
  required bool binary,
}) => [
  for (final value in values)
    binary
        ? value.toRadixString(2).padLeft(teletypewriterCodes[name]!.bits, '0')
        : '$value',
].join(' ');

List<({Map<String, int> codes, int? shift})> _pages(
  TeletypewriterCode code,
) => [
  (codes: code.letters, shift: code.toLetters),
  if (code.figures.isNotEmpty) (codes: code.figures, shift: code.toFigures),
  if (code.cyrillic.isNotEmpty) (codes: code.cyrillic, shift: code.toCyrillic),
];

/// Bringt [text] auf Zeichen, die der Code kennt: É bleibt, wo es eines gibt,
/// sonst wird es zu E. Kyrillisch werden Ё, Ъ und Ч zu Е, Ь und 4 (MTK-2).
String _prepare(String text, TeletypewriterCode code) {
  if (code.caseSensitive) {
    // Akzente nur entfernen, wo der Code das Zeichen nicht selbst hat.
    return [
      for (final rune in text.runes)
        switch (String.fromCharCode(rune)) {
          final c when code.letters.containsKey(c) => c,
          final c => removeAccents(c),
        },
    ].join();
  }
  return [
    for (final rune in text.toUpperCase().runes)
      switch (String.fromCharCode(rune)) {
        final c when code.letters.containsKey(c) => c,
        final c when code.cyrillic.containsKey(c) => c,
        'Ё' when code.cyrillic.isNotEmpty => 'Е',
        'Ъ' when code.cyrillic.isNotEmpty => 'Ь',
        'Ч' when code.cyrillic.isNotEmpty => '4',
        final c => removeAccents(c),
      },
  ].join();
}
