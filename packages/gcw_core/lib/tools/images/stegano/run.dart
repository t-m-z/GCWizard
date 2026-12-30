/// LSB-Steganografie: das Tool.
library;

import 'dart:typed_data';

import '../../../domain/images/image_file.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/lsb.dart';
import 'model.dart';

/// Ein Bild ohne Nachricht liefert Zeichensalat, so lang wie das Bild Platz
/// hat. Was länger ist als [_maxMessage], gilt darum nicht als Nachricht. Mit
/// AES und Base64 wird eine Nachricht länger, höchstens um das Sechsfache.
const _maxMessage = 5000;
const _maxBytes = _maxMessage * 6;

final class SteganoTool extends CodecTool<SteganoModel> {
  const SteganoTool();

  @override
  ToolDefinition get definition => steganoDefinition;

  @override
  SteganoModel create(FieldValues values) => (
    file: values.file('file'),
    message: values.mode == 'encode' ? values.text('message') : '',
    key: values.text('key'),
  );

  static const _keyTooLong = AppException(
    'error_stegano_key_length',
    fields: {'field': 'key'},
  );

  @override
  Future<Result<ToolOutput>> encode(SteganoModel model, RunContext ctx) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    if (model.message.length > _maxMessage) {
      return const Err(
        AppException(
          'error_stegano_message_length',
          fields: {'field': 'message'},
        ),
      );
    }
    final key = keyBytes(model.key);
    if (key == null) return const Err(_keyTooLong);
    switch (_samples(model)) {
      case Err(:final error):
        return Err(error);
      case Ok(value: final samples):
        final message = packMessage(
          model.message,
          model.key.isEmpty ? null : key,
        );
        final room = samples.data.length ~/ 8;
        if (message.length > room) {
          return Err(
            AppException(
              'error_stegano_capacity',
              fields: {'needed': message.length, 'room': room},
            ),
          );
        }
        await ctx.checkpoint();
        hideBytes(samples.data, message);
        final file = samplesPng('message.png', samples);
        return Ok(
          SectionsOutput([
            (
              labelKey: 'stegano.result',
              output: BinaryOutput(
                file.bytes,
                mime: file.mime!,
                name: file.name,
              ),
            ),
          ]),
        );
    }
  }

  @override
  Future<Result<ToolOutput>> decode(SteganoModel model, RunContext ctx) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    final key = keyBytes(model.key);
    if (key == null) return const Err(_keyTooLong);
    return _samples(model).flatMap((samples) {
      final bytes = readHiddenBytes(samples.data);
      if (bytes.isEmpty || bytes.length > _maxBytes) {
        return const Err(AppException('error_stegano_none'));
      }
      final text = unpackMessage(
        Uint8List.fromList(bytes),
        model.key.isEmpty ? null : key,
      );
      if (text == null) {
        return const Err(
          AppException('error_stegano_key', fields: {'field': 'key'}),
        );
      }
      return text.isEmpty || text.length > _maxMessage
          ? const Err(AppException('error_stegano_none'))
          : Ok(TextOutput(text));
    });
  }

  /// Bilder mit Farbtabelle haben je Punkt nur eine Nummer; darin würde die
  /// Nachricht die Farben vertauschen.
  static Result<Samples> _samples(SteganoModel model) =>
      readImage(model.file).map(
        (image) => imageSamples(
          image,
          channels: image.hasPalette ? image.palette!.numChannels : null,
        ),
      );
}

ToolEntry createEntry() => const ToolEntry(SteganoTool());
