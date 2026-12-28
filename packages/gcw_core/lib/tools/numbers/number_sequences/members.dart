/// Rechenfunktionen der Familie „Zahlenfolgen“ (TOOL-013, T4).
///
/// ID und Textschlüssel stehen als Daten in `members_data.dart`; hier hängen
/// nur die Funktionen daran. Ein Test hält beide Seiten gleich (EXT-037).
library;

import '../../../src/sequence_family.dart';

/// ID → Rechenfunktion (`n` ist 0-basiert). Jede ID aus
/// `numberSequenceMembers` braucht genau einen Eintrag.
const Map<String, SequenceFunction> numberSequenceFunctions = {
  'natural_numbers': naturalNumber,
  'fibonacci': fibonacciNumber,
  'primes': nthPrime,
};

/// Natürliche Zahlen: Position 0 → 1.
num naturalNumber(int n) => n + 1;

/// Fibonacci: 0, 1, 1, 2, 3, 5, … (Position 0 → 0).
int fibonacciNumber(int n) {
  var a = 0;
  var b = 1;
  for (var i = 0; i < n; i++) {
    final next = a + b;
    a = b;
    b = next;
  }
  return a;
}

/// n-te Primzahl (Position 0 → 2).
int nthPrime(int n) {
  var count = 0;
  var candidate = 1;
  while (count <= n) {
    candidate++;
    if (_isPrime(candidate)) count++;
  }
  return candidate;
}

bool _isPrime(int value) {
  if (value < 2) return false;
  for (var i = 2; i * i <= value; i++) {
    if (value % i == 0) return false;
  }
  return true;
}
