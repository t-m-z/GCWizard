/// Primzahlen (ARC-027).
library;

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
