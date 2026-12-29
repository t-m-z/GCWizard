/// Das Binärformat von Googles Protocol Buffers ohne Kenntnis des Schemas.
library;

import 'dart:convert';
import 'dart:typed_data';

enum FieldType { varint, fixed64, bytes, group, fixed32 }

/// Ein gelesenes Feld. [value] ist die Zahl bei [FieldType.varint] und den
/// festen Längen. Bytes können zugleich Text und Nachricht sein.
final class ProtoField {
  final int number;
  final FieldType type;
  final BigInt? value;
  final Uint8List? bytes;
  final String? text;
  final List<ProtoField>? message;
  const ProtoField(
    this.number,
    this.type, {
    this.value,
    this.bytes,
    this.text,
    this.message,
  });
}

/// Liest [input] hexadezimal oder als Base64. `null`, wenn es keins von beiden
/// ist.
Uint8List? readProtoInput(String input) {
  final text = input.replaceAll(RegExp(r'\s'), '');
  if (text.length.isEven && RegExp(r'^[0-9A-Fa-f]+$').hasMatch(text)) {
    return Uint8List.fromList([
      for (var i = 0; i < text.length; i += 2)
        int.parse(text.substring(i, i + 2), radix: 16),
    ]);
  }
  try {
    return base64.decode(base64.normalize(text));
  } on FormatException {
    return null;
  }
}

/// Alle Felder von [bytes]. `null`, wenn die Bytes keine Nachricht sind.
List<ProtoField>? decodeMessage(Uint8List bytes) {
  try {
    return _Reader(bytes).fields(0);
  } on FormatException {
    return null;
  }
}

/// Schreibt jeden Text als Feld mit der Nummer 1.
Uint8List encodeTexts(Iterable<String> texts) {
  final out = BytesBuilder();
  for (final text in texts) {
    final bytes = utf8.encode(text);
    out.addByte(1 << 3 | 2);
    var length = bytes.length;
    while (length > 127) {
      out.addByte(length & 127 | 128);
      length >>= 7;
    }
    out
      ..addByte(length)
      ..add(bytes);
  }
  return out.toBytes();
}

final class _Reader {
  final Uint8List _data;
  int _position = 0;
  _Reader(this._data);

  /// Tiefer verschachtelt ist keine echte Nachricht.
  static const _maxDepth = 50;

  List<ProtoField> fields(int depth, {int? group}) {
    if (depth > _maxDepth) throw const FormatException();
    final fields = <ProtoField>[];
    while (_position < _data.length) {
      final tag = _varint();
      final type = (tag & BigInt.from(7)).toInt();
      final big = tag >> 3;
      // Erlaubt sind die Feldnummern 1 bis 2^29 − 1.
      if (big == BigInt.zero || big.bitLength > 29)
        throw const FormatException();
      final number = big.toInt();
      switch (type) {
        case 0:
          fields.add(
            ProtoField(number, FieldType.varint, value: _varint().toSigned(64)),
          );
        case 1:
          fields.add(
            ProtoField(
              number,
              FieldType.fixed64,
              value: _fixed(8).toSigned(64),
            ),
          );
        case 2:
          final length = _varint();
          if (length > BigInt.from(_data.length - _position))
            throw const FormatException();
          final bytes = Uint8List.sublistView(
            _data,
            _position,
            _position += length.toInt(),
          );
          fields.add(
            ProtoField(
              number,
              FieldType.bytes,
              bytes: bytes,
              text: _text(bytes),
              message: bytes.isEmpty ? null : _nested(bytes, depth + 1),
            ),
          );
        case 3:
          fields.add(
            ProtoField(
              number,
              FieldType.group,
              message: this.fields(depth + 1, group: number),
            ),
          );
        case 4 when number == group:
          return fields;
        case 5:
          fields.add(ProtoField(number, FieldType.fixed32, value: _fixed(4)));
        default:
          throw const FormatException();
      }
    }
    if (group != null) throw const FormatException();
    return fields;
  }

  static List<ProtoField>? _nested(Uint8List bytes, int depth) {
    try {
      return _Reader(bytes).fields(depth);
    } on FormatException {
      return null;
    }
  }

  BigInt _varint() {
    var result = BigInt.zero;
    for (var shift = 0; shift < 64; shift += 7) {
      if (_position >= _data.length) throw const FormatException();
      final byte = _data[_position++];
      result |= BigInt.from(byte & 127) << shift;
      if (byte < 128) return result;
    }
    throw const FormatException();
  }

  BigInt _fixed(int length) {
    if (_position + length > _data.length) throw const FormatException();
    var result = BigInt.zero;
    for (var i = length - 1; i >= 0; i--) {
      result = result << 8 | BigInt.from(_data[_position + i]);
    }
    _position += length;
    return result;
  }

  /// Der Text, wenn alle Zeichen druckbar sind.
  static String? _text(Uint8List bytes) {
    try {
      final text = utf8.decode(bytes);
      final printable = text.runes.every(
        (r) => r == 9 || r == 10 || r == 13 || (r >= 32 && r < 127) || r > 0x9F,
      );
      return printable ? text : null;
    } on FormatException {
      return null;
    }
  }
}

/// Die Bits von [field] als Kommazahl, `null` bei anderen Feldern.
double? floatValue(ProtoField field) {
  final value = field.value;
  if (value == null || field.type == FieldType.varint) return null;
  final data = ByteData(8)
    ..setUint32(0, (value & BigInt.from(0xFFFFFFFF)).toInt(), Endian.little)
    ..setUint32(4, (value.toUnsigned(64) >> 32).toInt(), Endian.little);
  return field.type == FieldType.fixed32
      ? data.getFloat32(0, Endian.little)
      : data.getFloat64(0, Endian.little);
}

/// Zeigt [fields] eingerückt wie JSON, mit den Feldnummern als Namen.
String describeMessage(List<ProtoField> fields, [int indent = 0]) {
  final pad = '  ' * indent;
  return [
    'Message {',
    for (final field in fields)
      '$pad  ${field.number}: ${_describe(field, indent + 1)}',
    '$pad}',
  ].join('\n');
}

String _describe(ProtoField field, int indent) {
  if (field.value case final value?) return '$value';
  if (field.text case final text?) return jsonEncode(text);
  if (field.message case final message?)
    return describeMessage(message, indent);
  return '0x${toHex(field.bytes!)}';
}

String toHex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
