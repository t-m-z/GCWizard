/// Die Rechenvorschriften der Zahlenfolgen.
///
/// Formeln liefern den Wert an Index `n` (ab 0), Generatoren die Werte der
/// Reihe nach. Endliche Generatoren enden dort, wo auch die Listen der alten
/// App enden.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'look_and_say.dart';

final _three = BigInt.from(3);

// ------------------------------------------------------------------- Formeln

BigInt _powerOfTwo(int n) => BigInt.one << n;

/// 2^n - 1
BigInt mersenne(int n) => _powerOfTwo(n) - BigInt.one;

/// 2^n + 1
BigInt mersenneFermat(int n) => _powerOfTwo(n) + BigInt.one;

/// 2^(2^n) + 1
BigInt fermat(int n) => _powerOfTwo(1 << n) + BigInt.one;

/// (2^n - (-1)^n) / 3
BigInt jacobsthal(int n) =>
    (_powerOfTwo(n) + (n.isEven ? -BigInt.one : BigInt.one)) ~/ _three;

/// 2^n + (-1)^n
BigInt jacobsthalLucas(int n) =>
    _powerOfTwo(n) + (n.isEven ? BigInt.one : -BigInt.one);

BigInt jacobsthalOblong(int n) => jacobsthal(n) * jacobsthal(n + 1);

/// Exponenten p, für die 2^p - 1 eine Primzahl ist.
const mersenneExponents = [
  2, 3, 5, 7, 13, 17, 19, 31, 61, 89, 107, 127, 521, 607, 1279, 2203, 2281, //
  3217, 4253, 4423, 9689, 9941, 11213, 19937, 21701, 23209, 44497, 86243, //
  110503, 132049, 216091, 756839, 859433, 1257787, 1398269, 2976221, 3021377, //
  6972593, 13466917, 20996011, 24036583, 25964951, 30402457, 32582657, //
  37156667, 42643801, 43112609, 57885161, 74207281, 77232917, 82589933, //
  136279841,
];

BigInt mersenneExponent(int n) => BigInt.from(mersenneExponents[n]);
BigInt mersennePrime(int n) => mersenne(mersenneExponents[n]);

/// 2^(p-1) · (2^p - 1)
BigInt perfectNumber(int n) => mersennePrime(n) << (mersenneExponents[n] - 1);

/// 2^(p-1)
BigInt superperfectNumber(int n) => _powerOfTwo(mersenneExponents[n] - 1);

/// 1, 2, … n, … 2, 1 ergibt für diese n eine Primzahl.
const memorablePrimeIndexes = [10, 2446];

BigInt memorablePrimeIndex(int n) => BigInt.from(memorablePrimeIndexes[n]);

BigInt memorablePrime(int n) {
  final top = memorablePrimeIndexes[n];
  final text = StringBuffer();
  for (var i = 1; i < top; i++) {
    text.write(i);
  }
  for (var i = top; i > 0; i--) {
    text.write(i);
  }
  return BigInt.parse('$text');
}

// --------------------------------------------------------------- Rekursionen

/// a(n) = [factor] · a(n-1) + a(n-2)
Iterable<BigInt> _recurrence(int first, int second, {int factor = 1}) sync* {
  var a = BigInt.from(first);
  var b = BigInt.from(second);
  final f = BigInt.from(factor);
  while (true) {
    yield a;
    final next = (factor == 1 ? b : f * b) + a;
    a = b;
    b = next;
  }
}

Iterable<BigInt> fibonacci() => _recurrence(0, 1);
Iterable<BigInt> lucas() => _recurrence(2, 1);
Iterable<BigInt> pell() => _recurrence(0, 1, factor: 2);
Iterable<BigInt> pellLucas() => _recurrence(2, 2, factor: 2);

/// 0!, 1!, 2!, …
Iterable<BigInt> factorial() sync* {
  var value = BigInt.one;
  for (var n = 1; ; n++) {
    yield value;
    value *= BigInt.from(n);
  }
}

/// C(n+1) = C(n) · 2(2n+1) / (n+2)
Iterable<BigInt> catalan() sync* {
  var value = BigInt.one;
  for (var n = 0; ; n++) {
    yield value;
    value = value * BigInt.from(4 * n + 2) ~/ BigInt.from(n + 2);
  }
}

/// Erste Spalte des Bell-Dreiecks.
Iterable<BigInt> bell() sync* {
  var row = [BigInt.one];
  while (true) {
    yield row.first;
    final next = [row.last];
    for (final value in row) {
      next.add(next.last + value);
    }
    row = next;
  }
}

/// a(n) = a(n-1) - n, falls das positiv und neu ist, sonst a(n-1) + n.
Iterable<BigInt> recaman() sync* {
  final seen = {0};
  var value = 0;
  for (var n = 1; ; n++) {
    yield BigInt.from(value);
    final back = value - n;
    value = back > 0 && !seen.contains(back) ? back : value + n;
    seen.add(value);
  }
}

Iterable<BigInt> lookAndSayNumbers() sync* {
  var text = '1';
  while (true) {
    yield BigInt.parse(text);
    text = lookAndSay(text);
  }
}

// ------------------------------------------------------------ Eigenschaften

int _digitSum(int n, int Function(int digit) weight) {
  var sum = 0;
  for (var rest = n; rest > 0; rest ~/= 10) {
    sum += weight(rest % 10);
  }
  return sum;
}

/// Wiederholte Summe der Ziffernquadrate endet bei 1 (sonst bei 4).
Iterable<BigInt> happyNumbers() sync* {
  for (var n = 1; ; n++) {
    var value = n;
    while (value != 1 && value != 4) {
      value = _digitSum(value, (d) => d * d);
    }
    if (value == 1) yield BigInt.from(n);
  }
}

/// Durch die eigene Quersumme teilbar.
Iterable<BigInt> harshadNumbers() sync* {
  for (var n = 1; ; n++) {
    if (n % _digitSum(n, (d) => d) == 0) yield BigInt.from(n);
  }
}

/// Produkt aus genau drei verschiedenen Primzahlen.
Iterable<BigInt> sphenicNumbers() sync* {
  for (var n = 30; ; n++) {
    if (_isSphenic(n)) yield BigInt.from(n);
  }
}

bool _isSphenic(int n) {
  var rest = n;
  var factors = 0;
  for (var p = 2; p * p <= rest; p++) {
    if (rest % p != 0) continue;
    rest ~/= p;
    if (rest % p == 0 || ++factors > 2) return false;
  }
  return factors == 2 && rest > 1;
}

// -------------------------------------------------------------------- Siebe

/// Primzahlen bis 10^7, blockweise gesiebt: So bleibt der Anfang schnell.
Iterable<BigInt> primes() sync* {
  const limit = 10000000;
  const block = 1 << 16;
  final small = <int>[];
  for (var n = 2; n * n <= limit; n++) {
    if (small.takeWhile((p) => p * p <= n).every((p) => n % p != 0)) {
      small.add(n);
    }
  }
  final composite = Uint8List(block);
  for (var start = 0; start <= limit; start += block) {
    composite.fillRange(0, block, 0);
    for (final p in small) {
      if (p * p >= start + block) break;
      final first = math.max(p * p, (start + p - 1) ~/ p * p);
      for (var i = first - start; i < block; i += p) {
        composite[i] = 1;
      }
    }
    for (var i = start == 0 ? 2 : 0; i < block; i++) {
      if (start + i > limit) return;
      if (composite[i] == 0) yield BigInt.from(start + i);
    }
  }
}

/// Glückliche Zahlen: Aus 1, 3, 5, … wird der Reihe nach jede k-te Zahl
/// gestrichen, wobei k die nächste übrig gebliebene Zahl ist.
///
/// Ein Fenwick-Baum zählt, wie viele Zahlen übrig sind. Er findet die i-te
/// davon ohne Umkopieren.
Iterable<BigInt> luckyNumbers() sync* {
  const size = 714716; // ungerade Zahlen bis 1.429.431, der 100.000. Zahl
  const top = 1 << 19; // größte Zweierpotenz unter [size]
  final tree = Int32List(size + 1);
  for (var i = 1; i <= size; i++) {
    tree[i] = i & -i;
  }
  final removed = Uint8List(size + 1);
  var left = size;

  int select(int rank) {
    var node = 0;
    var rest = rank;
    for (var step = top; step > 0; step >>= 1) {
      final next = node + step;
      if (next <= size && tree[next] < rest) {
        node = next;
        rest -= tree[next];
      }
    }
    return node + 1;
  }

  void remove(int node) {
    removed[node] = 1;
    for (var i = node; i <= size; i += i & -i) {
      tree[i]--;
    }
  }

  for (var rank = 2; ; rank++) {
    final step = 2 * select(rank) - 1;
    if (step > left) break;
    final count = left ~/ step;
    // Von hinten, damit die vorderen Ränge gültig bleiben.
    for (var i = count; i > 0; i--) {
      remove(select(i * step));
    }
    left -= count;
  }
  for (var i = 1; i <= size; i++) {
    if (removed[i] == 0) yield BigInt.from(2 * i - 1);
  }
}
