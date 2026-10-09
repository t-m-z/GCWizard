part of 'package:gc_wizard/tools/images_and_files/jabcode/logic/jabcode.dart';

BigInt _lcg64Seed = BigInt.from(42);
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
  _lcg64Seed = ((BigInt.from(6364136223846793216) - BigInt.from(211)) * _lcg64Seed + BigInt.from(1)); //6364136223846793005 not possible in Java
  final upper32 = (_lcg64Seed.toUnsigned(64) >> 32).toUnsigned(32).toInt();
  return _temper(upper32);
}

void _setSeed(int seed) {
  _lcg64Seed = BigInt.from(seed);
}

int _mulWrap64(int a, int b) => a * b;
