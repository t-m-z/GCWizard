/// Gemeinsame Ein- und Ausgabe der Stromchiffren (RC4, Rabbit).
library;

import 'dart:typed_data';

import '../../../domain/bytes/byte_text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';

typedef ByteCipherModel = ({
  String input,
  String inputFormat,
  String key,
  String keyFormat,
  String iv,
  String ivFormat,
  String outputFormat,
});

ByteCipherModel byteCipherModel(FieldValues values, {bool iv = false}) => (
  input: values.text('input'),
  inputFormat: values.choice('input_format'),
  key: values.text('key'),
  keyFormat: values.choice('key_format'),
  iv: iv ? values.text('iv') : '',
  ivFormat: iv ? values.choice('iv_format') : byteCipherAuto,
  outputFormat: values.choice('output_format'),
);

/// Verknüpft die Eingabe mit dem Schlüsselstrom aus [keyStream]. Ver- und
/// Entschlüsseln ist dasselbe.
Result<ToolOutput> runByteCipher(
  ByteCipherModel model,
  Uint8List Function(Uint8List key, Uint8List? iv, int length) keyStream,
) {
  if (model.input.isEmpty) return const Ok(TextOutput(''));
  if (model.key.isEmpty) {
    return const Err(
      AppException('error_byte_cipher_no_key', fields: {'field': 'key'}),
    );
  }
  final data = <String, Uint8List>{};
  for (final (field, text, format) in [
    ('input', model.input, model.inputFormat),
    ('key', model.key, model.keyFormat),
    if (model.iv.isNotEmpty) ('iv', model.iv, model.ivFormat),
  ]) {
    final byteFormat = format == byteCipherAuto
        ? guessByteFormat(text)
        : ByteFormat.values.byName(format);
    final bytes = parseBytes(text, byteFormat);
    if (bytes == null) {
      return Err(
        AppException(
          byteFormat == ByteFormat.text
              ? 'error_byte_cipher_text'
              : 'error_byte_cipher_format',
          fields: {'field': field},
        ),
      );
    }
    data[field] = bytes;
  }
  final input = data['input']!;
  final stream = keyStream(data['key']!, data['iv'], input.length);
  return Ok(
    TextOutput(
      formatBytes([
        for (final (i, byte) in input.indexed) byte ^ stream[i],
      ], ByteFormat.values.byName(model.outputFormat)),
    ),
  );
}
