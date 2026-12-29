/// Zufallswerte aus einer Startzahl (ARC-027).
///
/// `Random(seed)` aus `dart:math` darf sich mit jeder Dart-Version ändern.
/// Dieselbe Startzahl soll aber immer und überall dasselbe ergeben, auch in
/// geteilten Links. Darum rechnet hier xoshiro128++ (Blackman und Vigna,
/// gemeinfrei) nur mit 32-Bit-Werten, die auch im Browser genau sind.
library;

const _mask = 0xFFFFFFFF;

int _rotate(int value, int count) =>
    ((value << count) & _mask) | (value >> (32 - count));

/// Produkt modulo 2^32 ohne Zwischenwerte über 2^53.
int _multiply(int a, int b) =>
    (((((a >> 16) * b) & 0xFFFF) * 0x10000) + (a & 0xFFFF) * b) & _mask;

/// Verteilt die Bits der Startzahl (Schlussschritt von MurmurHash3).
int _mix(int value) {
  var x = value;
  x = _multiply(x ^ (x >> 16), 0x85EBCA6B);
  x = _multiply(x ^ (x >> 13), 0xC2B2AE35);
  return x ^ (x >> 16);
}

final class SeededRandom {
  SeededRandom(int seed)
    : this.withState([
        for (var i = 1; i <= 4; i++) _mix((seed + i * 0x9E3779B9) & _mask),
      ]);

  /// Für Tests mit den Prüfwerten des Verfahrens. Nicht alle Werte dürfen 0
  /// sein.
  SeededRandom.withState(List<int> state) : _s = [...state];

  final List<int> _s;

  /// Nächster Wert, 0 bis 2^32 - 1.
  int next32() {
    final result = (_rotate((_s[0] + _s[3]) & _mask, 7) + _s[0]) & _mask;
    final t = (_s[1] << 9) & _mask;
    _s[2] ^= _s[0];
    _s[3] ^= _s[1];
    _s[1] ^= _s[2];
    _s[0] ^= _s[3];
    _s[2] ^= t;
    _s[3] = _rotate(_s[3], 11);
    return result;
  }

  /// Gleichverteilt von 0 bis [max] - 1; [max] höchstens 2^32.
  int nextInt(int max) {
    // Werte über dem letzten vollen Vielfachen verwerfen, sonst kämen kleine
    // Zahlen etwas öfter vor.
    final limit = 0x100000000 - 0x100000000 % max;
    while (true) {
      final value = next32();
      if (value < limit) return value % max;
    }
  }

  /// Gleichverteilt von 0 bis unter 1, mit 53 Bit wie `Random.nextDouble`.
  double nextDouble() =>
      ((next32() >> 5) * 0x4000000 + (next32() >> 6)) / 0x20000000000000;

  /// Dieselben Elemente in zufälliger Reihenfolge.
  List<T> shuffle<T>(List<T> list) => [
    for (final index in draw(list.length, list.length, repeat: false))
      list[index],
  ];

  /// [count] Zahlen von 0 bis [max] - 1. Ohne [repeat] ist jede höchstens
  /// einmal dabei, darum können es weniger sein.
  List<int> draw(int count, int max, {required bool repeat}) {
    if (repeat) return [for (var i = 0; i < count; i++) nextInt(max)];
    // Mischen nach Fisher und Yates; nur vertauschte Plätze werden gemerkt.
    final swapped = <int, int>{};
    return [for (var i = 0; i < count && i < max; i++) _take(swapped, i, max)];
  }

  int _take(Map<int, int> swapped, int i, int max) {
    final j = i + nextInt(max - i);
    final value = swapped[j] ?? j;
    swapped[j] = swapped[i] ?? i;
    return value;
  }
}
