import 'dart:math';
import 'dart:typed_data';

String encodeIEEE754(double number, bool bitLength32) {
  var byteData = ByteData(8);
  if (bitLength32) {
    byteData.setFloat32(0, number);
  } else {
    byteData.setFloat64(0, number);
  }
  var bytes = byteData.buffer.asUint8List();
  String result = bytes.map((b) => b.toRadixString(2).padLeft(8, '0')).join();

  if (bitLength32) {
    result = result.substring(0, 32);
  }

  return result;
}

double decodeIEEE754(String binary) {
  num result;

  switch (binary.length) {
    case 16:
      result = _decode(binary, 5, 10);
      break;
    case 32:
      result = _decode(binary, 8, 23);
      break;
    case 64:
      result = _decode(binary, 11, 52);
      break;
    case 128:
      result = _decode(binary, 15, 112);
      break;
    default:
      result = 0.0;
  }
  return result.toDouble();
}

num _decode(String binary, int eBits, int mBits) {
  int s = binary[0] == '1' ? -1 : 1;
  int maxE = (1 << eBits) - 1;
  int e = int.parse(binary.substring(1, eBits + 1), radix: 2);
  double m = BigInt.parse(binary.substring(eBits + 1), radix: 2) / BigInt.two.pow(mBits);

  if (e == maxE) {
    return m == 0 ? s * double.infinity : double.nan;
  }

  // Zero and subnormal numbers have no implicit leading 1
  if (e == 0) {
    e = 1;
  } else {
    m += 1;
  }

  // Two steps, since the power alone may be too small for a double
  int exponent = e - maxE ~/ 2;
  int half = exponent ~/ 2;
  return s * m * pow(2.0, half) * pow(2.0, exponent - half);
}
