/// Visuelle Kryptografie: das Tool.
library;

import 'dart:math';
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
import 'logic/layers.dart';
import 'model.dart';

final class VisualCryptographyTool extends CodecTool<VisualCryptographyModel> {
  const VisualCryptographyTool();

  @override
  ToolDefinition get definition => visualCryptographyDefinition;

  @override
  VisualCryptographyModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      first: values.file(encode ? 'file' : 'first'),
      second: encode ? values.optionalFile('key') : values.file('second'),
      offsetX: values.integer('offset_x'),
      offsetY: values.integer('offset_y'),
      scale: encode ? values.integer('scale') : 100,
      pixelSize: encode ? values.integer('pixel_size') : 1,
      seed: encode ? values.integer('seed') : 0,
    );
  }

  @override
  Future<Result<ToolOutput>> decode(
    VisualCryptographyModel model,
    RunContext ctx,
  ) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    final layers = <Layer>[];
    for (final file in [model.first, model.second!]) {
      switch (_layer(file)) {
        case Err(:final error):
          return Err(error);
        case Ok(:final value):
          layers.add(reduceToCells(value, detectCells(value)));
      }
      await ctx.checkpoint();
    }
    final [first, second] = layers;
    final (dx, dy) = (model.offsetX, model.offsetY);
    if (tooManyPixels(
          max(first.width, second.width) + dx.abs(),
          max(first.height, second.height) + dy.abs(),
        )
        case final error?) {
      return Err(error);
    }
    final stacked = _picture('stacked', stack(first, second, dx, dy));
    await ctx.checkpoint();
    final clean = cleaned(first, second, dx, dy);
    return Ok(
      SectionsOutput([
        (labelKey: 'visual_cryptography.stacked', output: stacked),
        if (clean != null)
          (
            labelKey: 'visual_cryptography.cleaned',
            output: _picture('cleaned', clean),
          ),
      ]),
    );
  }

  @override
  Future<Result<ToolOutput>> encode(
    VisualCryptographyModel model,
    RunContext ctx,
  ) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    final random = SeededRandom(model.seed);
    if (model.second case final keyFile?) {
      return switch (_layer(keyFile)) {
        Err(:final error) => Err(error),
        Ok(:final value) => _withKey(model, value, random),
      };
    }
    switch (readImage(model.first)) {
      case Err(:final error):
        return Err(error);
      case Ok(value: final image):
        int scaled(int size) => max(1, (size * model.scale / 100).round());
        final width = scaled(image.width), height = scaled(image.height);
        final (dx, dy) = (model.offsetX, model.offsetY);
        if (tooManyPixels(
              (width * 2 + dx.abs()) * model.pixelSize,
              (height * 2 + dy.abs()) * model.pixelSize,
            )
            case final error?) {
          return Err(error);
        }
        await ctx.checkpoint();
        final (first, second) = split(
          _dark(darkPixels(stretchImage(image, width, height), width, height)),
          dx,
          dy,
          random,
        );
        await ctx.checkpoint();
        return Ok(
          SectionsOutput([
            (
              labelKey: 'visual_cryptography.first',
              output: _picture('layer1', first, model.pixelSize),
            ),
            (
              labelKey: 'visual_cryptography.second',
              output: _picture('layer2', second, model.pixelSize),
            ),
          ]),
        );
    }
  }

  static Result<ToolOutput> _withKey(
    VisualCryptographyModel model,
    Layer keyImage,
    SeededRandom random,
  ) {
    final grid = detectCells(keyImage), key = reduceToCells(keyImage, grid);
    final width = key.width ~/ 2, height = key.height ~/ 2;
    if (width == 0 || height == 0) {
      return const Err(
        AppException('error_visual_cryptography_key', fields: {'field': 'key'}),
      );
    }
    return readImage(model.first).map((image) {
      // Mitten auf die Folie, größere Bilder verkleinert.
      final shrink = image.width > width || image.height > height;
      final small = darkPixels(
        image,
        shrink ? width : image.width,
        shrink ? height : image.height,
      );
      final left = (width - small.width) ~/ 2,
          top = (height - small.height) ~/ 2;
      final target = Layer(width, height);
      for (final (i, dark) in small.dark.indexed) {
        if (dark) {
          target.set(left + i % small.width, top + i ~/ small.width, 1);
        }
      }
      return SectionsOutput([
        (
          labelKey: 'visual_cryptography.first',
          output: _picture(
            'layer1',
            splitWithKey(target, key, model.offsetX, model.offsetY, random),
            grid.size,
          ),
        ),
      ]);
    });
  }

  static Result<Layer> _layer(FileValue file) =>
      readImage(file)
          .map((image) => _dark(darkPixels(image, image.width, image.height)));

  static Layer _dark(({int width, int height, List<bool> dark}) pixels) =>
      Layer(
        pixels.width,
        pixels.height,
        Uint8List.fromList([for (final dark in pixels.dark) dark ? 1 : 0]),
      );

  static ToolOutput _picture(String name, Layer layer, [int? scale]) {
    final file = cellsPng(
      '$name.png',
      layer.width,
      layer.height,
      layer.cells,
      const [0xFFFFFF, 0x000000],
      scale: scale ?? cellScale(layer.width, layer.height),
    );
    return BinaryOutput(file.bytes, mime: file.mime!, name: file.name);
  }
}

ToolEntry createEntry() => const ToolEntry(VisualCryptographyTool());
