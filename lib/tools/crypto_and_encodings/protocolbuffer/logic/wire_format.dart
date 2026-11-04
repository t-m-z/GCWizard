part of 'package:gc_wizard/tools/crypto_and_encodings/protocolbuffer/logic/protocolbuffer.dart';

enum _WireType {
  varint(0),
  fixed64(1),
  lengthDelimited(2),
  startGroup(3),
  endGroup(4),
  fixed32(5);

  const _WireType(this.value);

  final int value;

  static _WireType fromValue(int value) {
    switch (value) {
      case 0:
        return _WireType.varint;
      case 1:
        return _WireType.fixed64;
      case 2:
        return _WireType.lengthDelimited;
      case 3:
        return _WireType.startGroup;
      case 4:
        return _WireType.endGroup;
      case 5:
        return _WireType.fixed32;
      default:
        throw _ProtoDecodeException('Unknown wire type: $value');
    }
  }
}

typedef _FieldTag = ({int fieldNumber, _WireType wireType});

int _makeTag(int fieldNumber, _WireType wireType) {
  if (fieldNumber <= 0) {
    throw ArgumentError.value(
      fieldNumber,
      'fieldNumber',
      'Field numbers must be positive',
    );
  }
  return (fieldNumber << 3) | wireType.value;
}

_FieldTag _decodeTag(int tag) {
  final wireType = _WireType.fromValue(tag & 0x7);
  final fieldNumber = tag >>> 3;
  return (fieldNumber: fieldNumber, wireType: wireType);
}

/// Thrown when a byte sequence cannot be interpreted as valid Protocol
/// Buffers wire format data.
class _ProtoDecodeException implements Exception {
  _ProtoDecodeException(this.message);

  final String message;

  @override
  String toString() => 'ProtoDecodeException: $message';
}
