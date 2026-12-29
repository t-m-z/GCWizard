/// Summen, Quersummen und Produkte einer Zahlenliste (ARC-027).
///
/// Übernommen aus der alten App. Leere Listen ergeben 0. Alternierende
/// Quersummen gibt es nur ohne negative Zahlen, sonst ist das Ergebnis `null`.
library;

import '../text/text.dart';

final _ten = BigInt.from(10);

Iterable<BigInt> _big(List<int> list) => list.map(BigInt.from);

/// Vorzeichen wechselt ab dem zweiten Wert: `a - b + c …`.
BigInt _alternatingSum(Iterable<BigInt> values) {
  var sum = BigInt.zero;
  var positive = true;
  for (final value in values) {
    sum = positive ? sum + value : sum - value;
    positive = !positive;
  }
  return sum;
}

/// Vom letzten Wert an malnehmen und das Vorzeichen ab dem zweiten Wert
/// abwechselnd wechseln.
BigInt _alternatingProduct(List<BigInt> values) {
  if (values.isEmpty) return BigInt.zero;
  var product = values.last;
  var negative = true;
  for (final value in values.reversed.skip(1)) {
    product *= negative ? -value : value;
    negative = !negative;
  }
  return product;
}

List<BigInt> _digits(BigInt number) => [
  for (final unit in number.abs().toString().codeUnits)
    BigInt.from(unit - 0x30),
];

List<BigInt> _allDigits(List<int> list) => [
  for (final value in _big(list)) ..._digits(value),
];

BigInt _signed(BigInt number, BigInt value) =>
    number.isNegative ? -value : value;

BigInt _crossSum(BigInt number) => _signed(
  number,
  BigInt.from(
    number.abs().toString().codeUnits.fold(0, (sum, u) => sum + u - 0x30),
  ),
);

BigInt _crossProduct(BigInt number) =>
    _signed(number, _digits(number).reduce((a, b) => a * b));

BigInt _iterated(BigInt number, BigInt Function(BigInt) step) {
  var value = number;
  while (value.abs() >= _ten) {
    value = step(value);
  }
  return value;
}

BigInt? _unlessNegative(List<int> list, BigInt Function() calculate) =>
    list.any((value) => value < 0) ? null : calculate();

BigInt sum(List<int> list) => _big(list).fold(BigInt.zero, (a, b) => a + b);

BigInt product(List<int> list) =>
    list.isEmpty ? BigInt.zero : _big(list).reduce((a, b) => a * b);

BigInt sumAlternatedForward(List<int> list) => _alternatingSum(_big(list));

BigInt sumAlternatedBackward(List<int> list) =>
    _alternatingSum(_big(list.reversed.toList()));

BigInt productAlternated(List<int> list) =>
    _alternatingProduct(_big(list).toList());

/// Quersumme eines Ergebnisses, zum Beispiel der Summe oder des Produkts.
BigInt crossSumOf(BigInt number) => _crossSum(number);

BigInt crossSumIteratedOf(BigInt number) => _iterated(number, _crossSum);

BigInt? crossSumAlternatedForwardOf(List<int> list, BigInt number) =>
    _unlessNegative(list, () => _alternatingSum(_digits(number)));

BigInt? crossSumAlternatedBackwardOf(List<int> list, BigInt number) =>
    _unlessNegative(list, () => _alternatingSum(_digits(number).reversed));

/// Summe der Quersummen aller Zahlen.
BigInt crossSum(List<int> list) =>
    _big(list).map(_crossSum).fold(BigInt.zero, (a, b) => a + b);

BigInt crossSumIterated(List<int> list) => _iterated(crossSum(list), _crossSum);

BigInt? crossSumAlternatedForward(List<int> list) =>
    _unlessNegative(list, () => _alternatingSum(_allDigits(list)));

BigInt? crossSumAlternatedBackward(List<int> list) =>
    _unlessNegative(list, () => _alternatingSum(_allDigits(list).reversed));

/// Produkt der Querprodukte aller Zahlen.
BigInt crossProduct(List<int> list) => list.isEmpty
    ? BigInt.zero
    : _big(list).map(_crossProduct).reduce((a, b) => a * b);

BigInt crossProductIterated(List<int> list) =>
    _iterated(crossProduct(list), _crossProduct);

BigInt? crossProductAlternated(List<int> list) =>
    _unlessNegative(list, () => _alternatingProduct(_allDigits(list)));

int countDistinctCharacters(String text) => text.runes.toSet().length;

/// Lateinische Buchstaben, auch mit Akzent.
int countLetters(String text) =>
    RegExp('[A-Za-zßẞ]').allMatches(stripDiacritics(text)).length;

int countDigits(String text) => RegExp('[0-9]').allMatches(text).length;
