/// Bild strecken und stauchen: das Tool.
library;

import 'dart:math';

import '../../../domain/images/image_file.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ImageStretchShrinkTool extends CalcTool<ImageStretchShrinkModel> {
  const ImageStretchShrinkTool();

  @override
  ToolDefinition get definition => imageStretchShrinkDefinition;

  @override
  ImageStretchShrinkModel create(FieldValues values) => (
    file: values.file('file'),
    width: values.integer('width'),
    height: values.integer('height'),
  );

  @override
  Future<Result<ToolOutput>> run(
    ImageStretchShrinkModel model,
    RunContext ctx,
  ) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    switch (readImage(model.file)) {
      case Err(:final error):
        return Err(error);
      case Ok(value: final image):
        final width = max(1, image.width * model.width ~/ 100),
            height = max(1, image.height * model.height ~/ 100);
        if (tooManyPixels(width, height) case final error?) return Err(error);
        await ctx.checkpoint();
        final result = stretchImage(image, width, height);
        await ctx.checkpoint();
        final file = await writePng(result, 'stretched.png', ctx);
        return Ok(
          SectionsOutput([
            (
              labelKey: 'image_stretchshrink.result',
              output: BinaryOutput(
                file.bytes,
                mime: file.mime!,
                name: file.name,
              ),
            ),
            (
              labelKey: 'image_stretchshrink.size',
              output: TextOutput('$width × $height'),
            ),
          ]),
        );
    }
  }
}

ToolEntry createEntry() => const ToolEntry(ImageStretchShrinkTool());
