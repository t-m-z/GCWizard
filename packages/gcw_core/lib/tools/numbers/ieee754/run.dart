/// IEEE 754: das Tool.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Länge des Exponenten je Anzahl der Bits.
const _exponentBits = {16: 5, 32: 8, 64: 11, 128: 15};

/// Der Wert von 16, 32, 64 oder 128 Bits als Dezimalzahl, auch für 0,
/// unendlich, NaN und die sehr kleinen (denormalisierten) Zahlen.
String decodeIeee754(String bits) {
  final exponentBits = _exponentBits[bits.length]!;
  final fractionBits = bits.length - 1 - exponentBits;
  final sign = bits.startsWith('1') ? '-' : '';
  final maxExponent = (1 << exponentBits) - 1;
  final exponent = int.parse(bits.substring(1, 1 + exponentBits), radix: 2);
  var mantissa = BigInt.parse(bits.substring(1 + exponentBits), radix: 2);
  if (exponent == maxExponent) {
    return mantissa == BigInt.zero ? '$sign∞' : 'NaN';
  }
  if (exponent > 0) mantissa += BigInt.one << fractionBits;
  final power = max(exponent, 1) - maxExponent ~/ 2 - fractionBits;
  if (bits.length < 128) {
    // Genau: Beide Faktoren passen in ein double. Der zweite Schritt trennt
    // die kleinsten Zahlen, deren Potenz sonst schon 0 wäre.
    final half = power ~/ 2;
    final value = mantissa.toDouble() * pow(2.0, half) * pow(2.0, power - half);
    return '$sign$value';
  }
  return '$sign${_scientific(mantissa, power)}';
}

/// [mantissa] · 2^[power] mit 34 gültigen Stellen, so viele hat eine Zahl mit
/// 128 Bit.
String _scientific(BigInt mantissa, int power) {
  if (mantissa == BigInt.zero) return '0.0';
  const digits = 34;
  // value = numerator / denominator
  final numerator = power > 0 ? mantissa << power : mantissa;
  final denominator = power < 0 ? BigInt.one << -power : BigInt.one;
  var exponent = numerator.toString().length - denominator.toString().length;
  BigInt scaled() {
    final shift = digits - 1 - exponent;
    final ten = BigInt.from(10).pow(shift.abs());
    final n = shift > 0 ? numerator * ten : numerator;
    final d = shift < 0 ? denominator * ten : denominator;
    return (n * BigInt.two + d) ~/ (d * BigInt.two);
  }

  var text = '${scaled()}';
  if (text.length < digits) {
    exponent--;
    text = '${scaled()}';
  } else if (text.length > digits) {
    exponent++;
    text = '${scaled()}';
  }
  text = text.replaceFirst(RegExp(r'0+$'), '');
  if (exponent >= 0 && exponent < 21) {
    text = text.padRight(exponent + 2, '0');
    return '${text.substring(0, exponent + 1)}.${text.substring(exponent + 1)}';
  }
  if (exponent < 0 && exponent >= -6) {
    return "0.${'0' * (-exponent - 1)}$text";
  }
  final rest = text.length > 1 ? '.${text.substring(1)}' : '';
  return '${text[0]}${rest}e${exponent < 0 ? '' : '+'}$exponent';
}

final class Ieee754Tool extends CodecTool<Ieee754Model> {
  const Ieee754Tool();

  @override
  ToolDefinition get definition => ieee754Definition;

  @override
  Ieee754Model create(FieldValues values) => (
    input: values.text('input').trim(),
    single: values.mode == 'encode' && values.choice('bits') == 'single',
    little: values.choice('endian') == 'little',
  );

  @override
  Result<ToolOutput> encode(Ieee754Model model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final number = double.tryParse(
      model.input.replaceAll('−', '-').replaceFirst(',', '.'),
    );
    if (number == null || number.isNaN) return _error('error_ieee754_number');
    final data = ByteData(8);
    if (model.single) {
      data.setFloat32(0, number);
    } else {
      data.setFloat64(0, number);
    }
    final bytes = data.buffer.asUint8List(0, model.single ? 4 : 8);
    return Ok(
      TextOutput(
        [
          for (final byte in model.little ? bytes.reversed : bytes)
            byte.toRadixString(2).padLeft(8, '0'),
        ].join(),
      ),
    );
  }

  @override
  Result<ToolOutput> decode(Ieee754Model model, RunContext ctx) {
    var bits = model.input.replaceAll(RegExp(r'\s'), '');
    if (bits.isEmpty) return const Ok(TextOutput(''));
    if (!RegExp(r'^[01]+$').hasMatch(bits) ||
        !_exponentBits.containsKey(bits.length)) {
      return _error('error_ieee754_bits');
    }
    if (model.little) {
      bits = [
        for (var i = bits.length - 8; i >= 0; i -= 8) bits.substring(i, i + 8),
      ].join();
    }
    return Ok(TextOutput(decodeIeee754(bits)));
  }

  static Result<ToolOutput> _error(String code) =>
      Err(AppException(code, fields: const {'field': 'input'}));
}

ToolEntry createEntry() => const ToolEntry(Ieee754Tool());
