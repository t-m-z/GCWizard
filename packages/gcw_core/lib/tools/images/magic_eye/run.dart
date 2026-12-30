/// Magisches Auge: das Tool.
library;

import 'dart:typed_data';

import '../../../domain/images/image_file.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/files.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/generate.dart';
import 'logic/solve.dart';
import 'model.dart';

final class MagicEyeTool extends CodecTool<MagicEyeModel> {
  const MagicEyeTool();

  @override
  ToolDefinition get definition => magicEyeDefinition;

  @override
  MagicEyeModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      file: values.file('file'),
      offset: encode ? 0 : values.integer('offset'),
      texture: encode ? values.choice('texture') : '',
      pattern: encode ? values.optionalFile('pattern') : null,
      seed: encode ? values.integer('seed') : 0,
    );
  }

  @override
  Future<Result<ToolOutput>> decode(MagicEyeModel model, RunContext ctx) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    switch (_colors(model.file)) {
      case Err(:final error):
        return Err(error);
      case Ok(value: (:final width, :final height, channels: _, :final data)):
        if (width < minSolveWidth) return Err(_tooNarrow(minSolveWidth));
        if (model.offset >= width) {
          return Err(
            AppException(
              'error_magic_eye_offset',
              fields: {'field': 'offset', 'width': width},
            ),
          );
        }
        final offset = model.offset == 0
            ? await findOffset(width, height, data, ctx)
            : model.offset;
        await ctx.checkpoint();
        return Ok(
          SectionsOutput([
            _image(width, height, difference(width, data, offset)),
            (labelKey: 'magic_eye.used_offset', output: NumberOutput(offset)),
          ]),
        );
    }
  }

  @override
  Future<Result<ToolOutput>> encode(MagicEyeModel model, RunContext ctx) async {
    await ctx.checkpoint();
    final Samples hidden;
    switch (_colors(model.file)) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        hidden = value;
    }
    final (:width, :height, channels: _, :data) = hidden;
    if (width < minGenerateWidth) return Err(_tooNarrow(minGenerateWidth));
    if (tooManyPixels(width, height) case final error?) return Err(error);
    final ({int width, int height, Uint8List data}) texture;
    if (model.texture == 'image') {
      final file = model.pattern;
      if (file == null) {
        return const Err(
          AppException('error_magic_eye_pattern', fields: {'field': 'pattern'}),
        );
      }
      switch (_colors(file)) {
        case Err(:final error):
          return Err(error);
        case Ok(:final value):
          texture = (
            width: value.width,
            height: value.height,
            data: value.data,
          );
      }
    } else {
      final random = SeededRandom(model.seed);
      final dots = Uint8List(patternWidth * height * 3);
      for (var i = 0; i < dots.length; i++) {
        dots[i] = model.texture == 'gray' && i % 3 > 0
            ? dots[i - 1]
            : random.nextInt(256);
      }
      texture = (width: patternWidth, height: height, data: dots);
    }
    // Dunkles kommt nach vorn.
    final depth = Uint8List(width * height);
    for (var i = 0; i < depth.length; i++) {
      final r = data[i * 3], g = data[i * 3 + 1], b = data[i * 3 + 2];
      depth[i] = 255 - (0.299 * r + 0.587 * g + 0.114 * b).round();
    }
    final result = await generate(width, height, depth, texture, ctx);
    return Ok(SectionsOutput([_image(width, height, result)]));
  }

  static Result<Samples> _colors(FileValue file) =>
      readImage(file).map((image) => imageSamples(image, channels: 3));

  static AppException _tooNarrow(int width) =>
      AppException('error_magic_eye_width', fields: {'width': width});

  static ({String labelKey, ToolOutput output}) _image(
    int width,
    int height,
    Uint8List data,
  ) {
    final file = samplesPng('magic_eye.png', (
      width: width,
      height: height,
      channels: 3,
      data: data,
    ));
    return (
      labelKey: 'magic_eye.result',
      output: BinaryOutput(file.bytes, mime: file.mime!, name: file.name),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(MagicEyeTool());
