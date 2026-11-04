part of 'package:gc_wizard/tools/crypto_and_encodings/protocolbuffer/logic/protocolbuffer.dart';

enum _ByteOutputFormat {
  hex,
  base64,
}

Map<String, String> _encodeProtocolBuffer(
  List<String> messages, {
  int fieldNumber = 1,
  _ByteOutputFormat format = _ByteOutputFormat.hex,
}) {
  final writer = _ProtoWriter();
  for (final message in messages) {
    writer.writeString(fieldNumber, message);
  }
  final bytes = writer.toBytes();

  final String key;
  final String encoded;
  final _ByteInputFormat inputFormat;

  switch (format) {
    case _ByteOutputFormat.hex:
      key = 'hex';
      encoded = _bytesToHex(bytes);
      inputFormat = _ByteInputFormat.hex;
    case _ByteOutputFormat.base64:
      key = 'base64';
      encoded = base64Encode(bytes);
      inputFormat = _ByteInputFormat.base64;
  }

  final detail =
      bytes.isEmpty ? '' : describeProtocolBuffer(encoded, format: inputFormat);

  return {key: encoded, 'detail': detail};
}

String _bytesToHex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
