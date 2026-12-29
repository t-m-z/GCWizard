/// Primzahlen (ARC-027).
library;

import '../../src/run_contract.dart';

/// Alle Primzahlen bis [limit], aufsteigend (Sieb des Eratosthenes).
List<int> primesUpTo(int limit) {
  final composite = List.filled(limit < 1 ? 1 : limit + 1, false);
  final primes = <int>[];
  for (var n = 2; n <= limit; n++) {
    if (composite[n]) continue;
    primes.add(n);
    for (var multiple = n * n; multiple <= limit; multiple += n) {
      composite[multiple] = true;
    }
  }
  return primes;
}

/// Die ersten 78.499 Primzahlen, bis zur ersten über einer Million.
final List<int> primesToMillion = primesUpTo(1000003);

final _smallPrimes = [for (final prime in primesUpTo(1000)) BigInt.from(prime)];

/// Ist [n] eine Primzahl? Test nach Miller und Rabin mit den ersten 25
/// Primzahlen als Basis: sicher bis über 3·10^24, darüber ist ein Irrtum
/// praktisch ausgeschlossen.
bool isPrime(BigInt n) {
  if (n < BigInt.two) return false;
  for (final prime in _smallPrimes) {
    if (n == prime) return true;
    if (n % prime == BigInt.zero) return false;
  }
  final last = n - BigInt.one;
  var odd = last;
  var twos = 0;
  while (odd.isEven) {
    odd >>= 1;
    twos++;
  }
  for (final base in _smallPrimes.take(25)) {
    var x = base.modPow(odd, n);
    if (x == BigInt.one || x == last) continue;
    var composite = true;
    for (var i = 1; i < twos && composite; i++) {
      x = x * x % n;
      composite = x != last;
    }
    if (composite) return false;
  }
  return true;
}

/// Die Primfaktoren von [n] (ab 2), aufsteigend und so oft, wie sie vorkommen.
/// Kleine findet die Division, große das Verfahren von Pollard (Rho).
Future<List<BigInt>> primeFactors(BigInt n, RunContext ctx) async {
  final factors = <BigInt>[];
  for (final prime in _smallPrimes) {
    while (n % prime == BigInt.zero) {
      factors.add(prime);
      n ~/= prime;
    }
  }
  final open = [if (n > BigInt.one) n];
  while (open.isNotEmpty) {
    final value = open.removeLast();
    if (isPrime(value)) {
      factors.add(value);
      continue;
    }
    final factor = await _factor(value, ctx);
    open.addAll([factor, value ~/ factor]);
  }
  return factors..sort();
}

/// Ein echter Teiler der zusammengesetzten Zahl [n].
Future<BigInt> _factor(BigInt n, RunContext ctx) async {
  for (var c = BigInt.one; ; c += BigInt.one) {
    BigInt next(BigInt x) => (x * x + c) % n;
    var slow = BigInt.two;
    var fast = BigInt.two;
    while (true) {
      // Erst nach 100 Schritten den teuren ggT rechnen; geht er dabei in n
      // auf, noch einmal einzeln.
      final (startSlow, startFast) = (slow, fast);
      var product = BigInt.one;
      for (var i = 0; i < 100; i++) {
        slow = next(slow);
        fast = next(next(fast));
        product = product * (slow - fast).abs() % n;
      }
      await ctx.checkpoint();
      var divisor = product.gcd(n);
      if (divisor == BigInt.one) continue;
      if (divisor == n) {
        (slow, fast) = (startSlow, startFast);
        do {
          slow = next(slow);
          fast = next(next(fast));
          divisor = (slow - fast).abs().gcd(n);
        } while (divisor == BigInt.one);
      }
      if (divisor == n) break; // mit einem anderen c weiter
      return divisor;
    }
  }
}
