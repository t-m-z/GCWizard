/// QR-Code: das Tool.
library;

import '../../../domain/barcodes/barcode_reader.dart';
import '../../../domain/images/image_file.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/qr.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Heller Rand in Feldern, wie ihn die Norm (ISO/IEC 18004) verlangt.
const _border = 4;

final class QrCodeTool extends CodecTool<QrCodeModel> {
  const QrCodeTool();

  @override
  ToolDefinition get definition => qrCodeDefinition;

  @override
  QrCodeModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      input: encode ? values.text('input') : '',
      level: encode ? values.choice('level') : 'low',
      version: encode ? values.integer('version') : 1,
      moduleSize: encode ? values.integer('module_size') : 1,
      file: encode ? null : values.file('file'),
    );
  }

  @override
  Result<ToolOutput> encode(QrCodeModel model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final modules = qrModulesOrNull(
      model.input,
      level: QrLevel.values.byName(model.level),
      version: model.version,
    );
    if (modules == null) {
      return const Err(
        AppException('error_qr_code_length', fields: {'field': 'input'}),
      );
    }
    final size = modules.length;
    final pixels = (size + 2 * _border) * model.moduleSize;
    if (tooManyPixels(pixels, pixels) case final error?) return Err(error);
    final file = cellsPng(
      'qr_code.png',
      size,
      size,
      [
        for (final row in modules)
          for (final dark in row) dark ? 1 : 0,
      ],
      const [0xFFFFFF, 0x000000],
      scale: model.moduleSize,
      border: _border * model.moduleSize,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'qr_code.result',
          output: BinaryOutput(file.bytes, mime: file.mime!, name: file.name),
        ),
        (
          labelKey: 'qr_code.version_used',
          output: TextOutput('${(size - 17) ~/ 4} ($size × $size)'),
        ),
      ]),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(QrCodeModel model, RunContext ctx) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    switch (readImage(model.file!)) {
      case Err(:final error):
        return Err(
          AppException(error.code, fields: {...error.fields, 'field': 'file'}),
        );
      case Ok(:final value):
        final codes = await readBarcodes(value, ctx);
        if (codes.isEmpty) {
          return const Err(
            AppException('error_qr_code_nothing', fields: {'field': 'file'}),
          );
        }
        return Ok(
          SectionsOutput([
            for (final (:type, :text) in codes) ...[
              (labelKey: 'qr_code.content', output: TextOutput(text)),
              (labelKey: 'qr_code.type', output: TextOutput(type)),
            ],
          ]),
        );
    }
  }
}

ToolEntry createEntry() => const ToolEntry(QrCodeTool());
