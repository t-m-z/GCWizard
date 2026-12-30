/// Binärcode zu Bild: das Tool.
library;

import '../../../domain/images/image_file.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import '../../../domain/images/cells_from_text.dart';
import 'model.dart';

final class BinaryToImageTool extends CalcTool<BinaryToImageModel> {
  const BinaryToImageTool();

  @override
  ToolDefinition get definition => binary2imageDefinition;

  @override
  BinaryToImageModel create(FieldValues values) => (
    input: values.text('input'),
    layout: values.choice('layout'),
    count: values.integer('count'),
    invert: values.flag('invert'),
  );

  @override
  Result<ToolOutput> run(BinaryToImageModel model, RunContext ctx) {
    final signs = codeSigns(model.input);
    if (signs == null) {
      return const Err(
        AppException('error_binary2image_signs', fields: {'field': 'input'}),
      );
    }
    final lines = cellsFromText(
      model.input,
      signs: signs,
      layout: model.layout,
      count: model.count,
      invert: model.invert,
    );
    final width = lines.first.length, height = lines.length;
    if (tooManyPixels(width, height) case final error?) return Err(error);
    final file = cellsPng(
      'binary.png',
      width,
      height,
      [for (final line in lines) ...line],
      const [0xFFFFFF, 0x000000],
      scale: cellScale(width, height),
      border: 10,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'binary2image.image',
          output: BinaryOutput(file.bytes, mime: file.mime!, name: file.name),
        ),
        (labelKey: 'binary2image.size', output: TextOutput('$width × $height')),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(BinaryToImageTool());
