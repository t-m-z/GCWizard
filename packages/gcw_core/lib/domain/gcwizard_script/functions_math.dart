/// Rechnen, Zahlensysteme, Zufall und Typprüfungen im Skript.
library;

import 'dart:math';
import 'dart:typed_data';

import '../numeral_bases/numeral_bases.dart';
import '../primes/divisors.dart';
import '../primes/primes.dart';
import 'state.dart';
import 'values.dart';

/// Namen, die ohne Zuweisung für eine Zahl stehen.
const scriptConstants = <String, double>{
  'PI': pi,
  'EULER': e,
  'PHI': 1.618033988749895,
  // Silberner Schnitt.
  'RHO': 2.414213562373095,
  'CONWAY': 1.303577269034296,
  'APERY': 1.2020569031595942,
  'SQRT2': 1.4142135623730951,
  'SQRT3': 1.7320508075688772,
  'SQRT5': 2.23606797749979,
  'STEFANBOLTZMANN': 5.670374419e-8,
  'BOLTZMANN': 1.380649e-23,
};

ScriptFunction _real(double Function(double x) apply) =>
    (arguments: 1, call: (_, args) => Real(apply(toReal(args[0]))));

ScriptFunction _test(bool Function(Object value) test) =>
    (arguments: 1, call: (_, args) => test(args[0]) ? 1 : 0);

ScriptFunction _whole(double Function(double x) apply) => (
  arguments: 1,
  call: (_, args) => switch (args[0]) {
    final int value => value,
    final value => wholeNumber(apply(toReal(value))),
  },
);

final ScriptFunction _gcd = (
  arguments: 2,
  call: (_, args) => _divisor(args[0], args[1]),
);

final ScriptFunction _lcm = (
  arguments: 2,
  call: (_, args) {
    final product = (toReal(args[0]) * toReal(args[1])).abs();
    return product == 0
        ? Real.zero
        : divide(Real(product), _divisor(args[0], args[1]));
  },
);

final ScriptFunction _digitSum = (
  arguments: 1,
  call: (_, args) => _digits(args[0]),
);

final ScriptFunction _digitalRoot = (
  arguments: 1,
  call: (_, args) {
    var sum = _digits(args[0]);
    while (sum > 9) {
      sum = _digits(sum);
    }
    return sum;
  },
);

int _divisor(Object a, Object b) {
  // Nachkommastellen zählen nicht.
  int whole(Object value) => switch (wholeNumber(toReal(value))) {
    final int number => number,
    _ => throw ScriptError.range,
  };
  return whole(a).gcd(whole(b));
}

int _digits(Object value) {
  if (!isNumber(value)) throw ScriptError.type;
  return [
    for (final unit in '$value'.codeUnits)
      if (unit >= 0x30 && unit <= 0x39) unit - 0x30,
  ].fold(0, (sum, digit) => sum + digit);
}

final scriptMathFunctions = <String, ScriptFunction>{
  'ABS': (
    arguments: 1,
    call: (_, args) => switch (args[0]) {
      final int value => value.abs(),
      final value => Real(toReal(value).abs()),
    },
  ),
  'ACOS': _real(acos),
  'ASIN': _real(asin),
  'ATAN': _real(atan),
  'COS': _real(cos),
  'SIN': _real(sin),
  'TAN': _real(tan),
  'DEG': _real((x) => x * 180 / pi),
  'RAD': _real((x) => x * pi / 180),
  'EXP': _real(exp),
  'LN': _real(log),
  'LOG': _real((x) => log(x) / log(10)),
  'SQRT': _real(sqrt),
  'SQR': (arguments: 1, call: (_, args) => multiply(args[0], args[0])),
  'POW': (arguments: 2, call: (_, args) => power(args[0], args[1])),
  'MOD': (arguments: 2, call: (_, args) => modulo(args[0], args[1])),
  'DIV': (
    arguments: 2,
    call: (_, args) => switch ((args[0], args[1])) {
      (final int a, final int b) when b != 0 => a ~/ b,
      (final a, final b) => wholeNumber(
        toReal(divide(a, b)).truncateToDouble(),
      ),
    },
  ),
  'CEIL': _whole((x) => x.ceilToDouble()),
  'FLOOR': _whole((x) => x.floorToDouble()),
  'TRUNC': _whole((x) => x.truncateToDouble()),
  'FRAC': (
    arguments: 1,
    call: (_, args) => switch (args[0]) {
      int() => 0,
      final value => Real(toReal(value) - toReal(value).truncateToDouble()),
    },
  ),
  'ROUND': (
    arguments: 2,
    call: (_, args) {
      final value = toReal(args[0]), places = toInteger(args[1]);
      if (places < 0 || places > 20) throw ScriptError.range;
      return Real(double.parse(value.toStringAsFixed(places)));
    },
  ),
  'SGN': (arguments: 1, call: (_, args) => compare(toNumber(args[0]), 0)),
  'FAC': (
    arguments: 1,
    call: (_, args) {
      final number = toWhole(args[0]);
      Object result = 1;
      // Ab 171 wird es unendlich.
      for (var i = 2; i <= min(number, 171); i++) {
        result = multiply(result, i);
      }
      return result;
    },
  ),
  'GCD': _gcd,
  'GGT': _gcd,
  'LCM': _lcm,
  'KGV': _lcm,
  'CSUM': _digitSum,
  'QSUM': _digitSum,
  'ICSUM': _digitalRoot,
  'IQSUM': _digitalRoot,
  'ISPRIME': _test((value) => isPrime(BigInt.from(toInteger(value)))),
  'ISSQR': _test((value) {
    final number = toInteger(value);
    if (number < 0) return false;
    final root = sqrt(number).round();
    return root * root == number;
  }),
  'DIVISORS': (
    arguments: 2,
    call: (state, args) {
      final list = toList(args[0]), number = toInteger(args[1]);
      state.pending = () async {
        list.addAll(ScriptList(await divisorsOf(number, state.ctx)));
      };
      return '';
    },
  ),
  'SUM': (
    arguments: 1,
    call: (_, args) => Real(
      toList(args[0]).items
          .where(isNumber)
          .fold(0.0, (sum, value) => sum + toReal(value)),
    ),
  ),
  'RND': (
    arguments: 1,
    call: (state, args) {
      if (toReal(args[0]) != 0) state.lastRandom = state.random.nextDouble();
      return Real(state.lastRandom);
    },
  ),
  'POLAR': (
    arguments: 3,
    call: (_, args) {
      final x = toReal(args[1]), y = toReal(args[2]);
      final angle = atan2(y, x) * 180 / pi;
      toList(args[0])
        ..add(_places(8, sqrt(x * x + y * y)))
        ..add(_places(8, angle < 0 ? angle + 360 : angle));
      return '';
    },
  ),
  'CARTHESIAN': (
    arguments: 3,
    call: (_, args) {
      final radius = toReal(args[1]), angle = toReal(args[2]) * pi / 180;
      toList(args[0])
        ..add(_places(7, radius * cos(angle)))
        ..add(_places(7, radius * sin(angle)));
      return '';
    },
  ),
  'CONVERTBASE': (
    arguments: 3,
    call: (_, args) {
      final text = isNumber(args[0]) ? '${args[0]}' : toText(args[0]);
      final from = toInteger(args[1]), to = toInteger(args[2]);
      if (text.length > maxNumeralBaseInput) throw ScriptError.tooLarge;
      return convertBase(text, from, to);
    },
  ),
  'FLOATTOBINARY': (
    arguments: 2,
    call: (_, args) {
      final value = toReal(args[0]);
      final data = ByteData(8);
      switch (toInteger(args[1])) {
        case 32:
          data.setFloat32(0, value);
        case 64:
          data.setFloat64(0, value);
        default:
          throw ScriptError.argument;
      }
      return [
        for (var i = 0; i < toInteger(args[1]) ~/ 8; i++)
          data.getUint8(i).toRadixString(2).padLeft(8, '0'),
      ].join();
    },
  ),
  'BINARYTOFLOAT': (
    arguments: 1,
    call: (_, args) => Real(_readBits(toText(args[0]))),
  ),
  'ISNUMBER': _test(isNumber),
  'ISINT': _test((value) => value is int),
  'ISDOUBLE': _test((value) => value is Real),
  'ISCHAR': _test((value) => value is String && value.length == 1),
  'ISSTRING': _test((value) => value is String),
  'ISLIST': _test((value) => value is ScriptList),
};

Object toNumber(Object value) =>
    isNumber(value) ? value : throw ScriptError.type;

Real _places(int places, double value) =>
    Real(value.isFinite ? double.parse(value.toStringAsFixed(places)) : value);

/// IEEE 754 mit 16, 32, 64 oder 128 Bit.
double _readBits(String bits) {
  final exponentBits = switch (bits.length) {
    16 => 5,
    32 => 8,
    64 => 11,
    128 => 15,
    _ => throw ScriptError.argument,
  };
  if (!RegExp(r'^[01]+$').hasMatch(bits)) throw ScriptError.argument;
  final sign = bits[0] == '1' ? -1 : 1;
  final top = (1 << exponentBits) - 1;
  final exponent = int.parse(bits.substring(1, exponentBits + 1), radix: 2);
  final fraction = bits.substring(exponentBits + 1);
  final mantissa =
      BigInt.parse(fraction, radix: 2) / BigInt.two.pow(fraction.length);
  if (exponent == top) {
    return mantissa == 0 ? sign * double.infinity : double.nan;
  }
  final real = exponent == 0 ? mantissa : mantissa + 1;
  final shift = max(exponent, 1) - top ~/ 2;
  // In zwei Schritten: Die Potenz allein kann zu klein sein.
  final half = shift ~/ 2;
  return sign * real * pow(2.0, half) * pow(2.0, shift - half);
}
