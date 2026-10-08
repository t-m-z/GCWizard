part of 'package:gc_wizard/tools/images_and_files/jabcode/logic/jabcode.dart';

int _lcg64Seed = 42;
const int _mask64 = -1;
const int _mask32 = 0xFFFFFFFF;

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

int _lcg64Temper() {
  _lcg64Seed = (_mulWrap64(6364136223846793005, _lcg64Seed) + 1) & _mask64;
  final upper32 = (_lcg64Seed >> 32) & _mask32;
  return _temper(upper32);
}

void _setSeed(int seed) {
  _lcg64Seed = seed;
}

int _mulWrap64(int a, int b) => a * b;
