part of 'package:gc_wizard/tools/crypto_and_encodings/protocolbuffer/logic/protocolbuffer.dart';

typedef _VarintResult = ({int value, int bytesRead});

void _writeVarint(BytesBuilder out, int value) {
  var v = value;
  while (true) {
    if ((v & ~0x7F) == 0) {
      out.addByte(v & 0x7F);
      return;
    }
    out.addByte((v & 0x7F) | 0x80);
    v = v >>> 7;
  }
}

_VarintResult _readVarint(List<int> data, int offset, [int? end]) {
  final limit = end ?? data.length;
  var result = 0;
  var shift = 0;
  var pos = offset;
  while (true) {
    if (pos >= limit) {
      throw _ProtoDecodeException('Truncated varint at offset $offset');
    }
    if (shift >= 64) {
      throw _ProtoDecodeException('Varint at offset $offset is too long');
    }
    final byte = data[pos++];
    result |= (byte & 0x7F) << shift;
    if ((byte & 0x80) == 0) {
      return (value: result, bytesRead: pos - offset);
    }
    shift += 7;
  }
}

int _zigZagEncode(int n) => (n << 1) ^ (n >> 63);

int _zigZagDecode(int n) => (n >>> 1) ^ -(n & 1);
