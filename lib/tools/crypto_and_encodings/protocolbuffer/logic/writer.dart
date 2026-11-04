part of 'package:gc_wizard/tools/crypto_and_encodings/protocolbuffer/logic/protocolbuffer.dart';

class _ProtoWriter {
  final BytesBuilder _out = BytesBuilder(copy: false);

  int get length => _out.length;

  void writeInt32(int fieldNumber, int value) =>
      _writeVarintField(fieldNumber, value);

  void writeInt64(int fieldNumber, int value) =>
      _writeVarintField(fieldNumber, value);

  void writeUint32(int fieldNumber, int value) =>
      _writeVarintField(fieldNumber, value.toUnsigned(32));

  void writeUint64(int fieldNumber, int value) =>
      _writeVarintField(fieldNumber, value);

  void writeSint32(int fieldNumber, int value) =>
      _writeVarintField(fieldNumber, _zigZagEncode(value));

  void writeSint64(int fieldNumber, int value) =>
      _writeVarintField(fieldNumber, _zigZagEncode(value));

  void writeBool(int fieldNumber, bool value) =>
      _writeVarintField(fieldNumber, value ? 1 : 0);

  void writeEnum(int fieldNumber, int value) =>
      _writeVarintField(fieldNumber, value);

  void _writeVarintField(int fieldNumber, int value) {
    writeTag(fieldNumber, _WireType.varint);
    _writeVarint(_out, value);
  }

  void writeFixed32(int fieldNumber, int value) {
    writeTag(fieldNumber, _WireType.fixed32);
    final bd = ByteData(4)..setUint32(0, value, Endian.little);
    _out.add(bd.buffer.asUint8List());
  }

  void writeSfixed32(int fieldNumber, int value) {
    writeTag(fieldNumber, _WireType.fixed32);
    final bd = ByteData(4)..setInt32(0, value, Endian.little);
    _out.add(bd.buffer.asUint8List());
  }

  void writeFloat(int fieldNumber, double value) {
    writeTag(fieldNumber, _WireType.fixed32);
    final bd = ByteData(4)..setFloat32(0, value, Endian.little);
    _out.add(bd.buffer.asUint8List());
  }

  void writeFixed64(int fieldNumber, int value) {
    writeTag(fieldNumber, _WireType.fixed64);
    _writeFixed64Bytes(value);
  }

  void writeSfixed64(int fieldNumber, int value) {
    writeTag(fieldNumber, _WireType.fixed64);
    _writeFixed64Bytes(value);
  }

  void _writeFixed64Bytes(int value) {
    final low = value & 0xFFFFFFFF;
    final high = (value >>> 32) & 0xFFFFFFFF;
    final bd = ByteData(8)
      ..setUint32(0, low, Endian.little)
      ..setUint32(4, high, Endian.little);
    _out.add(bd.buffer.asUint8List());
  }

  void writeDouble(int fieldNumber, double value) {
    writeTag(fieldNumber, _WireType.fixed64);
    final bd = ByteData(8)..setFloat64(0, value, Endian.little);
    _out.add(bd.buffer.asUint8List());
  }

  void writeString(int fieldNumber, String value) =>
      writeBytesField(fieldNumber, utf8.encode(value));

  void writeBytesField(int fieldNumber, List<int> value) {
    writeTag(fieldNumber, _WireType.lengthDelimited);
    _writeVarint(_out, value.length);
    _out.add(value);
  }

  void writeMessageField(int fieldNumber, List<int> encodedMessage) =>
      writeBytesField(fieldNumber, encodedMessage);

  void writePackedVarint(
    int fieldNumber,
    Iterable<int> values, {
    int Function(int value) convert = _identity,
  }) {
    final packed = BytesBuilder(copy: false);
    for (final v in values) {
      _writeVarint(packed, convert(v));
    }
    writeBytesField(fieldNumber, packed.toBytes());
  }

  void writePackedFixed32(
    int fieldNumber,
    Iterable<num> values, {
    required void Function(ByteData bd, num value) put,
  }) {
    final list = values.toList(growable: false);
    final data = ByteData(4 * list.length);
    for (var i = 0; i < list.length; i++) {
      put(ByteData.sublistView(data, i * 4, i * 4 + 4), list[i]);
    }
    writeBytesField(fieldNumber, data.buffer.asUint8List());
  }

  void writePackedFixed64(
    int fieldNumber,
    Iterable<num> values, {
    required void Function(ByteData bd, num value) put,
  }) {
    final data = ByteData(8 * values.length);
    var offset = 0;
    for (final v in values) {
      put(ByteData.sublistView(data, offset, offset + 8), v);
      offset += 8;
    }
    writeBytesField(fieldNumber, data.buffer.asUint8List());
  }

  void writeTag(int fieldNumber, _WireType wireType) =>
      _writeVarint(_out, _makeTag(fieldNumber, wireType));

  void writeRawBytes(List<int> bytes) => _out.add(bytes);

  Uint8List toBytes() => _out.toBytes();

  static int _identity(int value) => value;
}
