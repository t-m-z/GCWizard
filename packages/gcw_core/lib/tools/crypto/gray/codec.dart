/// Gray-Code: Zahlen → Gray-Code und zurück (TOOL-006). Übernommen aus der alten
/// App; gleiche Eingaben liefern gleiche Ergebnisse.
///
/// https://web.archive.org/web/20071011164305/http://en.wikipedia.org/wiki/Gray_code
library;

import 'model.dart';

List<BigInt> encodeGray(GrayModel model) => [
  for (final number in _numbers(model)) number ^ (number >> 1),
];

List<BigInt> decodeGray(GrayModel model) => [
  for (final code in _numbers(model)) _decode(code),
];

BigInt _decode(BigInt code) {
  // Jedes Bit ist das XOR aller höheren Bits: erst um 1 verschoben, dann um 2,
  // 4, 8 … – so genügen wenige Schritte auch bei langen Zahlen.
  final length = code.bitLength;
  for (var shift = 1; shift < length; shift *= 2) {
    code ^= code >> shift;
  }
  return code;
}

/// Alles, was keine Ziffer der Basis ist, trennt Zahlen.
Iterable<BigInt> _numbers(GrayModel model) =>
    RegExp(model.binary ? '[01]+' : '[0-9]+')
        .allMatches(model.input)
        .map((match) => BigInt.parse(match[0]!, radix: model.binary ? 2 : 10));
