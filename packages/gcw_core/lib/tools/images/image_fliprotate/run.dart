/// Bild spiegeln und drehen: erst spiegeln, dann drehen.
library;

import '../../../domain/images/image_file.dart';
import '../../../src/fields.dart';
import '../../../src/files.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ImageFlipRotateTool extends CalcTool<ImageFlipRotateModel> {
  const ImageFlipRotateTool();

  @override
  ToolDefinition get definition => imageFlipRotateDefinition;

  @override
  ImageFlipRotateModel create(FieldValues values) => ImageFlipRotateModel(
    values.file('file'),
    horizontal: values.flag('horizontal'),
    vertical: values.flag('vertical'),
    rotate: int.parse(values.choice('rotate')),
  );

  @override
  Future<Result<ToolOutput>> run(
    ImageFlipRotateModel model,
    RunContext ctx,
  ) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    switch (readImage(model.file)) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        await ctx.checkpoint();
        final image = flipRotate(
          value,
          horizontal: model.horizontal,
          vertical: model.vertical,
          rotate: model.rotate,
        );
        await ctx.checkpoint();
        final file = await writePng(image, _outputName(model.file), ctx);
        return Ok(BinaryOutput(file.bytes, mime: file.mime!, name: file.name));
    }
  }
}

/// Ein eigener Name, damit das Speichern nicht das Original überschreibt.
String _outputName(FileValue file) {
  final dot = file.name.lastIndexOf('.');
  final base = dot > 0 ? file.name.substring(0, dot) : file.name;
  return '$base-fliprotate.png';
}

ToolEntry createEntry() => const ToolEntry(ImageFlipRotateTool());
