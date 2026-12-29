/// Bacon-Chiffre: jeder Buchstabe als fünf Zeichen A oder B.
library;

import '../text/text.dart';

/// 24 Buchstaben wie bei Bacon: J wird I, V wird U.
const _original = 'ABCDEFGHIKLMNOPQRSTUWXYZ';
const _full = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Schreibt [text] als A und B. Zeichen ohne Code fallen weg.
String encodeBacon(String text, {required bool full}) {
  var letters = removeAccents(text).toUpperCase();
  if (!full) letters = letters.replaceAll('J', 'I').replaceAll('V', 'U');
  final alphabet = full ? _full : _original;
  return [
    for (final letter in letters.split(''))
      if (letter.isNotEmpty && alphabet.contains(letter))
        alphabet
            .indexOf(letter)
            .toRadixString(2)
            .padLeft(5, '0')
            .replaceAll('0', 'A')
            .replaceAll('1', 'B'),
  ].join();
}

/// Liest [code], alles außer A und B zählt nicht. Gruppen ohne Buchstaben
/// werden `□`, ein unvollständiger Rest fällt weg.
String decodeBacon(String code, {required bool full}) {
  final alphabet = full ? _full : _original;
  final signs = code.toUpperCase().replaceAll(RegExp('[^AB]'), '');
  final text = StringBuffer();
  for (var i = 0; i + 5 <= signs.length; i += 5) {
    final value = int.parse(
      signs.substring(i, i + 5).replaceAll('A', '0').replaceAll('B', '1'),
      radix: 2,
    );
    text.write(value < alphabet.length ? alphabet[value] : '□');
  }
  return '$text';
}

/// Vertauscht A und B.
String swapBacon(String code) =>
    code.replaceAll('A', '_').replaceAll('B', 'A').replaceAll('_', 'B');

/// `0` und `1` als A und B.
String baconFromBinary(String code) => code
    .replaceAll(RegExp('[^01]'), '')
    .replaceAll('0', 'A')
    .replaceAll('1', 'B');

String baconToBinary(String code) =>
    code.replaceAll('A', '0').replaceAll('B', '1');
