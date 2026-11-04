part of 'package:gc_wizard/tools/crypto_and_encodings/protocolbuffer/logic/protocolbuffer.dart';

class _ProtoReader {
  _ProtoReader(this._data) : _end = _data.length;

  _ProtoReader.view(Uint8List data, int start, int end)
      : _data = data,
        _pos = start,
        _end = end;

  final Uint8List _data;
  int _pos = 0;
  final int _end;

  bool get isAtEnd => _pos >= _end;

  int get remaining => _end - _pos;

  _FieldTag readTag() {
    final tag = _readRawVarint();
    return _decodeTag(tag);
  }

  int _readRawVarint() {
    final result = _readVarint(_data, _pos, _end);
    _pos += result.bytesRead;
    return result.value;
  }

  int readInt32() => _readRawVarint().toSigned(32);

  int readInt64() => _readRawVarint();

  int readUint32() => _readRawVarint().toUnsigned(32);

  int readUint64() => _readRawVarint();

  int readSint32() => _zigZagDecode(_readRawVarint()).toSigned(32);

  int readSint64() => _zigZagDecode(_readRawVarint());

  bool readBool() => _readRawVarint() != 0;

  int readEnum() => _readRawVarint().toSigned(32);

  int readFixed32() => _readByteData(4).getUint32(0, Endian.little);

  int readSfixed32() => _readByteData(4).getInt32(0, Endian.little);

  double readFloat() => _readByteData(4).getFloat32(0, Endian.little);

  int readFixed64() {
    final bd = _readByteData(8);
    final low = bd.getUint32(0, Endian.little);
    final high = bd.getUint32(4, Endian.little);
    return low | (high << 32);
  }

  int readSfixed64() {
    final bd = _readByteData(8);
    final low = bd.getUint32(0, Endian.little);
    final high = bd.getUint32(4, Endian.little);
    return low | (high << 32);
  }

  double readDouble() => _readByteData(8).getFloat64(0, Endian.little);

  ByteData _readByteData(int byteCount) {
    _requireRemaining(byteCount);
    final bd = ByteData.sublistView(_data, _pos, _pos + byteCount);
    _pos += byteCount;
    return bd;
  }

  String readString() => utf8.decode(readBytesField());

  Uint8List readBytesField() {
    final len = _readRawVarint();
    if (len < 0) {
      throw _ProtoDecodeException('Negative length-delimited size: $len');
    }
    _requireRemaining(len);
    final bytes = Uint8List.sublistView(_data, _pos, _pos + len);
    _pos += len;
    return bytes;
  }

  _ProtoReader readMessageField() {
    final len = _readRawVarint();
    if (len < 0) {
      throw _ProtoDecodeException('Negative length-delimited size: $len');
    }
    _requireRemaining(len);
    final nested = _ProtoReader.view(_data, _pos, _pos + len);
    _pos += len;
    return nested;
  }

  List<int> readPackedVarint({int Function(int value) convert = _identity}) {
    final nested = readMessageField();
    final result = <int>[];
    while (!nested.isAtEnd) {
      result.add(convert(nested._readRawVarint()));
    }
    return result;
  }

  List<T> readPackedFixed32<T>(T Function(ByteData bd) get) {
    final bytes = readBytesField();
    if (bytes.length % 4 != 0) {
      throw _ProtoDecodeException(
        'Packed fixed32 field length ${bytes.length} is not a multiple of 4',
      );
    }
    return [
      for (var i = 0; i < bytes.length; i += 4)
        get(ByteData.sublistView(bytes, i, i + 4)),
    ];
  }

  List<T> readPackedFixed64<T>(T Function(ByteData bd) get) {
    final bytes = readBytesField();
    if (bytes.length % 8 != 0) {
      throw _ProtoDecodeException(
        'Packed fixed64 field length ${bytes.length} is not a multiple of 8',
      );
    }
    return [
      for (var i = 0; i < bytes.length; i += 8)
        get(ByteData.sublistView(bytes, i, i + 8)),
    ];
  }

  void skipField(_WireType wireType) {
    switch (wireType) {
      case _WireType.varint:
        _readRawVarint();
      case _WireType.fixed64:
        _requireRemaining(8);
        _pos += 8;
      case _WireType.lengthDelimited:
        readBytesField();
      case _WireType.fixed32:
        _requireRemaining(4);
        _pos += 4;
      case _WireType.startGroup:
        _skipGroup();
      case _WireType.endGroup:
        throw _ProtoDecodeException('Unexpected standalone end-group marker');
    }
  }

  void _skipGroup() {
    while (true) {
      if (isAtEnd) {
        throw _ProtoDecodeException('Truncated group: missing end-group tag');
      }
      final tag = readTag();
      if (tag.wireType == _WireType.endGroup) {
        return;
      }
      skipField(tag.wireType);
    }
  }

  void _requireRemaining(int byteCount) {
    if (_pos + byteCount > _end) {
      throw _ProtoDecodeException(
        'Truncated message: need $byteCount bytes, only $remaining remain',
      );
    }
  }

  static int _identity(int value) => value;
}
