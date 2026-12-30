/// Tuppers Formel: das Tool.
library;

import '../../../domain/barcodes/barcode_reader.dart';
import '../../../domain/images/image_file.dart';
import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/tupper.dart';
import 'logic/tupper_board.dart';
import 'model.dart';

final class TupperFormulaTool extends CodecTool<TupperModel>
    implements HasBoardInput {
  const TupperFormulaTool();

  @override
  ToolDefinition get definition => tupperFormulaDefinition;

  @override
  TupperModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      k: encode ? '' : values.text('k'),
      file: encode ? values.optionalFile('file') : null,
      board: encode ? values.text('board') : '',
      width: values.integer('width'),
      height: values.integer('height'),
      colors: values.integer('colors'),
    );
  }

  @override
  BoardInput boardInput(Map<String, Object?> values) {
    int number(String id, int fallback, int min, int max) =>
        switch (values[id]) {
          final int value => value.clamp(min, max),
          _ => fallback,
        };
    return tupperBoard(
      '${values['board'] ?? ''}',
      width: number('width', 106, 1, 640),
      height: number('height', 17, 1, 480),
      colors: number('colors', 2, 2, 24),
    );
  }

  @override
  Result<ToolOutput> encode(TupperModel model, RunContext ctx) {
    final (width, height) = (model.width, model.height);
    final Result<List<int>> cells = switch (model.file) {
      null => Ok(readTupperCells(model.board, width, height, model.colors)),
      final file => readImage(file).map((image) {
        // Das Bild steht verkleinert in der Mitte.
        final small = darkPixels(image, width, height);
        final left = (width - small.width) ~/ 2,
            top = (height - small.height) ~/ 2;
        final result = List.filled(width * height, 0);
        for (final (i, dark) in small.dark.indexed) {
          if (!dark) continue;
          result[(top + i ~/ small.width) * width + left + i % small.width] = 1;
        }
        return result;
      }),
    };
    return cells.map(
      (cells) => SectionsOutput([
        (
          labelKey: 'tupper_formula.k',
          output: TextOutput(
            '${tupperNumber(cells, width, height, model.colors)}',
          ),
        ),
        (labelKey: 'tupper_formula.image', output: _picture(cells, model)),
      ]),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(TupperModel model, RunContext ctx) async {
    final text = model.k.replaceAll(RegExp(r'[\s.,_]'), '');
    if (!RegExp(r'^[0-9]+$').hasMatch(text)) {
      return const Err(
        AppException('error_tupper_formula_k', fields: {'field': 'k'}),
      );
    }
    final k = BigInt.parse(text);
    final cells = tupperImage(k, model.width, model.height, model.colors);
    final codes = await readBarcodeCells(
      [for (final cell in cells) _isDark(tupperColors[cell])],
      model.width,
      ctx,
    );
    return Ok(
      SectionsOutput([
        (labelKey: 'tupper_formula.image', output: _picture(cells, model)),
        for (final code in codes)
          (labelKey: 'tupper_formula.code', output: TextOutput(code.text)),
        (
          labelKey: 'tupper_formula.needed',
          output: TextOutput('${tupperWidth(k, model.height, model.colors)}'),
        ),
      ]),
    );
  }

  static bool _isDark(int color) =>
      (color >> 16 & 0xFF) + 2 * (color >> 8 & 0xFF) + (color & 0xFF) < 512;

  static ToolOutput _picture(List<int> cells, TupperModel model) {
    final file = cellsPng(
      'tupper.png',
      model.width,
      model.height,
      cells,
      tupperColors,
      scale: cellScale(model.width, model.height),
      border: 10,
    );
    return BinaryOutput(file.bytes, mime: file.mime!, name: file.name);
  }
}

ToolEntry createEntry() => const ToolEntry(TupperFormulaTool());
