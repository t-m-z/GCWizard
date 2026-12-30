/// JAB Code: das Tool.
library;

import '../../../domain/images/image_file.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/jab_code.dart';
import 'logic/jab_reader.dart';
import 'logic/jab_text.dart';
import 'model.dart';

/// Heller Rand in Feldern wie in der alten App.
const _border = 2;

/// Mehr Bytes passen in keinen Code; das Suchen der kürzesten Kodierung dauert
/// sonst unnötig.
const _maxBytes = 12000;

final class JabCodeTool extends CodecTool<JabCodeModel> {
  const JabCodeTool();

  @override
  ToolDefinition get definition => jabCodeDefinition;

  @override
  JabCodeModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      input: encode ? values.text('input') : '',
      colors: encode ? int.parse(values.choice('colors')) : 8,
      level: encode ? values.integer('level') : 1,
      moduleSize: encode ? values.integer('module_size') : 1,
      file: encode ? null : values.file('file'),
    );
  }

  @override
  Result<ToolOutput> encode(JabCodeModel model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final bytes = jabBytes(model.input);
    final code = bytes.length > _maxBytes
        ? null
        : jabEncode(bytes, colors: model.colors, level: model.level);
    if (code == null) {
      return const Err(
        AppException('error_jab_code_length', fields: {'field': 'input'}),
      );
    }
    final (:width, :height, :modules, :colors) = code;
    final scale = model.moduleSize;
    if (tooManyPixels(
          (width + 2 * _border) * scale,
          (height + 2 * _border) * scale,
        )
        case final error?) {
      return Err(error);
    }
    final file = cellsPng(
      'jab_code.png',
      width,
      height,
      modules,
      colors,
      scale: scale,
      border: _border * scale,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'tool.jab_code',
          output: BinaryOutput(file.bytes, mime: file.mime!, name: file.name),
        ),
        (labelKey: 'jab_code.size', output: TextOutput('$width × $height')),
      ]),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(JabCodeModel model, RunContext ctx) async {
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    switch (readImage(model.file!)) {
      case Err(:final error):
        return Err(
          AppException(error.code, fields: {...error.fields, 'field': 'file'}),
        );
      case Ok(:final value):
        final content = await readJabCode(value, ctx);
        if (content == null) {
          return const Err(
            AppException('error_jab_code_nothing', fields: {'field': 'file'}),
          );
        }
        return Ok(
          SectionsOutput([
            (
              labelKey: content.complete
                  ? 'jab_code.content'
                  : 'jab_code.content_partial',
              output: TextOutput(jabText(content.bytes)),
            ),
          ]),
        );
    }
  }
}

ToolEntry createEntry() => const ToolEntry(JabCodeTool());
