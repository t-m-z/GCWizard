part of 'package:gc_wizard/tools/crypto_and_encodings/protocolbuffer/logic/protocolbuffer.dart';

enum _ByteInputFormat {
  auto,
  hex,
  base64,
}

class _DecodedField {
  _DecodedField({
    required this.fieldNumber,
    required this.wireType,
    required this.value,
    this.text,
    this.message,
  });

  final int fieldNumber;

  final _WireType wireType;

  final Object value;

  final String? text;

  final List<_DecodedField>? message;

  String describe({int indent = 0}) {
    final pad = '  ' * indent;
    final buffer = StringBuffer();
    switch (wireType) {
      case _WireType.varint:
        buffer.writeln('${pad}field $fieldNumber (varint) = $value');
      case _WireType.fixed32:
        buffer.writeln('${pad}field $fieldNumber (fixed32) = $value');
      case _WireType.fixed64:
        buffer.writeln('${pad}field $fieldNumber (fixed64) = $value');
      case _WireType.lengthDelimited:
        final bytes = value as Uint8List;
        buffer.writeln(
          '${pad}field $fieldNumber (length-delimited, ${bytes.length} '
          'bytes) = ${_hex(bytes)}',
        );
        final text = this.text;
        if (text != null) {
          buffer.writeln('$pad  as string: ${jsonEncode(text)}');
        }
        final nested = message;
        if (nested != null && nested.isNotEmpty) {
          buffer.writeln('$pad  as nested message:');
          for (final field in nested) {
            buffer.write(field.describe(indent: indent + 2));
          }
        }
      case _WireType.startGroup:
        buffer.writeln('${pad}field $fieldNumber (group):');
        for (final field in message ?? const []) {
          buffer.write(field.describe(indent: indent + 1));
        }
      case _WireType.endGroup:
        // Never produced standalone by decodeProtocolBuffer.
        buffer.writeln('${pad}field $fieldNumber (end group)');
    }
    return buffer.toString();
  }

  @override
  String toString() => describe();
}

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

List<_DecodedField> decodeProtocolBufferFields(
  String input, {
  _ByteInputFormat format = _ByteInputFormat.auto,
}) {
  final bytes = _stringToBytes(input, format);
  return _decodeFields(_ProtoReader(bytes));
}

String describeProtocolBuffer(
  String input, {
  _ByteInputFormat format = _ByteInputFormat.auto,
}) {
  final fields = decodeProtocolBufferFields(input, format: format);
  return fields.map((f) => f.describe()).join();
}

Map<String, String> _decodeProtocolBuffer(
  String input, {
  _ByteInputFormat format = _ByteInputFormat.auto,
}) {
  final fields = decodeProtocolBufferFields(input, format: format);
  return {
    'json': _fieldsToPseudoJson(fields, 0),
    'detail': fields.map((f) => f.describe()).join(),
  };
}

String _fieldsToPseudoJson(List<_DecodedField> fields, int indent) {
  final outerPad = '  ' * indent;
  final innerPad = '  ' * (indent + 1);
  final buffer = StringBuffer('Message {\n');
  for (final field in fields) {
    buffer.writeln(
      '$innerPad${field.fieldNumber}: ${_pseudoJsonValue(field, indent + 1)}',
    );
  }
  buffer.write('$outerPad}');
  return buffer.toString();
}

String _pseudoJsonValue(_DecodedField field, int indent) {
  switch (field.wireType) {
    case _WireType.varint:
    case _WireType.fixed32:
    case _WireType.fixed64:
      return '${field.value}';
    case _WireType.lengthDelimited:
      final text = field.text;
      if (text != null) {
        return jsonEncode(text);
      }
      final nested = field.message;
      if (nested != null) {
        return _fieldsToPseudoJson(nested, indent);
      }
      return '0x${_hex(field.value as Uint8List)}';
    case _WireType.startGroup:
      return _fieldsToPseudoJson(field.message ?? const [], indent);
    case _WireType.endGroup:
      return 'null';
  }
}

List<_DecodedField> _decodeFields(_ProtoReader reader,
    {bool insideGroup = false}) {
  final fields = <_DecodedField>[];
  while (!reader.isAtEnd) {
    final tag = reader.readTag();
    if (tag.wireType == _WireType.endGroup) {
      if (insideGroup) return fields;
      throw _ProtoDecodeException('Unexpected standalone end-group marker');
    }
    switch (tag.wireType) {
      case _WireType.varint:
        fields.add(_DecodedField(
          fieldNumber: tag.fieldNumber,
          wireType: tag.wireType,
          value: reader.readInt64(),
        ));
      case _WireType.fixed32:
        fields.add(_DecodedField(
          fieldNumber: tag.fieldNumber,
          wireType: tag.wireType,
          value: reader.readFixed32(),
        ));
      case _WireType.fixed64:
        fields.add(_DecodedField(
          fieldNumber: tag.fieldNumber,
          wireType: tag.wireType,
          value: reader.readFixed64(),
        ));
      case _WireType.lengthDelimited:
        final data = reader.readBytesField();
        fields.add(_DecodedField(
          fieldNumber: tag.fieldNumber,
          wireType: tag.wireType,
          value: data,
          text: _tryDecodeText(data),
          message: _tryDecodeNested(data),
        ));
      case _WireType.startGroup:
        final groupFields = _decodeFields(reader, insideGroup: true);
        fields.add(_DecodedField(
          fieldNumber: tag.fieldNumber,
          wireType: tag.wireType,
          value: groupFields,
          message: groupFields,
        ));
      case _WireType.endGroup:
        break;
    }
  }
  if (insideGroup) {
    throw _ProtoDecodeException('Truncated group: missing end-group tag');
  }
  return fields;
}

List<_DecodedField>? _tryDecodeNested(Uint8List bytes) {
  if (bytes.isEmpty) return null;
  try {
    return _decodeFields(_ProtoReader(bytes));
  } on _ProtoDecodeException {
    return null;
  }
}

String? _tryDecodeText(Uint8List bytes) {
  String text;
  try {
    text = utf8.decode(bytes, allowMalformed: false);
  } on FormatException {
    return null;
  }
  final printable = text.runes.every(
    (r) =>
        r == 0x09 ||
        r == 0x0a ||
        r == 0x0d ||
        (r >= 0x20 && r != 0x7f && !(r >= 0x80 && r <= 0x9f)),
  );
  return printable ? text : null;
}

Uint8List _stringToBytes(String input, _ByteInputFormat format) {
  switch (format) {
    case _ByteInputFormat.hex:
      return _hexToBytes(input);
    case _ByteInputFormat.base64:
      return base64.decode(_stripWhitespace(input));
    case _ByteInputFormat.auto:
      if (_looksLikeHex(input)) {
        return _hexToBytes(input);
      }
      try {
        return base64.decode(_stripWhitespace(input));
      } on FormatException {
        throw FormatException(
          'Input is neither a valid hex string nor valid base64',
          input,
        );
      }
  }
}

String _stripWhitespace(String s) => s.replaceAll(RegExp(r'\s+'), '');

bool _looksLikeHex(String s) {
  final clean = _stripWhitespace(s);
  if (clean.isEmpty || clean.length.isOdd) return false;
  return RegExp(r'^[0-9a-fA-F]+$').hasMatch(clean);
}

Uint8List _hexToBytes(String s) {
  final clean = _stripWhitespace(s);
  if (clean.isEmpty || clean.length.isOdd) {
    throw FormatException(
      'Hex string must be non-empty with an even number of digits',
      s,
    );
  }
  final out = Uint8List(clean.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    final byteStr = clean.substring(i * 2, i * 2 + 2);
    final byte = int.tryParse(byteStr, radix: 16);
    if (byte == null) {
      throw FormatException('Invalid hex byte "$byteStr"', s, i * 2);
    }
    out[i] = byte;
  }
  return out;
}
