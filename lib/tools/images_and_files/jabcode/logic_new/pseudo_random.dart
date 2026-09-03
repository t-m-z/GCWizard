part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

/// 64-Bit-LCG-Zustand (entspricht `static uint64_t lcg64_seed = 42;`)
int _lcg64Seed = 42;

/// Maskiert einen int auf 64 Bit unsigned-Semantik (Dart-int ist 64-Bit signed,
/// wir arbeiten hier bewusst mit Zweierkomplement-Wraparound wie in C mit
/// uint64_t / unsigned Overflow).
const int _mask64 = -1; // alle 64 Bit gesetzt (Dart int ist 64-bit)
const int _mask32 = 0xFFFFFFFF;

/// `uint32_t temper(uint32_t x)`
int _temper(int x) {
  x &= _mask32;
  x ^= (x >> 11);
  x ^= (x << 7) & 0x9D2C5680;
  x &= _mask32;
  x ^= (x << 15) & 0xEFC60000;
  x &= _mask32;
  x ^= (x >> 18);
  return x & _mask32;
}

/// `uint32_t lcg64_temper()`
/// Original: `lcg64_seed = 6364136223846793005ULL * lcg64_seed + 1;`
/// `return temper(lcg64_seed >> 32);`
int _lcg64Temper() {
  // 64-Bit-Multiplikation mit Wraparound (entspricht unsigned uint64_t Overflow in C).
  _lcg64Seed = (_mulWrap64(6364136223846793005, _lcg64Seed) + 1) & _mask64;
  final upper32 = (_lcg64Seed >> 32) & _mask32;
  return _temper(upper32);
}

/// `void setSeed(uint64_t seed)`
void _setSeed(int seed) {
  _lcg64Seed = seed;
}

/// Multipliziert zwei Werte mit 64-Bit-Wraparound-Semantik wie `uint64_t` in C.
/// Dart-`int` ist auf der Dart-VM 64-bit signed mit Wraparound bei arithmetischen
/// Operationen, was für die reine Bitmuster-Berechnung hier ausreicht.
int _mulWrap64(int a, int b) => a * b;
