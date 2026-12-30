/// Farbkorrektur: das Tool.
library;

import 'dart:math';

import '../../../domain/images/image_file.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/adjust.dart';
import 'model.dart';

/// So lang ist die längste Seite der Vorschau höchstens (Punkte).
const _previewSize = 1000;

/// So viele Punkte rechnet das Tool am Stück.
const _block = 200000;

final class ImageColorcorrectionsTool
    extends CalcTool<ImageColorcorrectionsModel> {
  const ImageColorcorrectionsTool();

  @override
  ToolDefinition get definition => imageColorcorrectionsDefinition;

  @override
  ImageColorcorrectionsModel create(FieldValues values) {
    double number(String id, [int unit = 1]) => values.integer(id) / unit;
    return (
      file: values.file('file'),
      preview: values.choice('size') == 'preview',
      edges: number('edges', 100),
      adjustment: (
        invert: values.flag('invert'),
        grayscale: values.flag('grayscale'),
        brightness: number('brightness'),
        exposure: number('exposure', 100),
        saturation: number('saturation', 100),
        contrast: number('contrast'),
        gamma: number('gamma', 100),
        hue: number('hue'),
        red: number('red'),
        green: number('green'),
        blue: number('blue'),
      ),
    );
  }

  @override
  Future<Result<ToolOutput>> run(
    ImageColorcorrectionsModel model,
    RunContext ctx,
  ) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    switch (readImage(model.file)) {
      case Err(:final error):
        return Err(error);
      case Ok(value: final original):
        await ctx.checkpoint();
        final image = model.preview
            ? fitImage(original, _previewSize)
            : original;
        final samples = imageSamples(
          model.edges > 0 ? detectEdges(image, model.edges) : image,
          channels: 4,
        );
        final points = samples.width * samples.height;
        for (var from = 0; from < points; from += _block) {
          await ctx.checkpoint();
          adjust(
            samples.data,
            from,
            min(from + _block, points),
            model.adjustment,
          );
        }
        await ctx.checkpoint();
        final file = samplesPng('colors.png', samples);
        return Ok(
          SectionsOutput([
            (
              labelKey: 'image_colorcorrections.result',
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
}

ToolEntry createEntry() => const ToolEntry(ImageColorcorrectionsTool());
