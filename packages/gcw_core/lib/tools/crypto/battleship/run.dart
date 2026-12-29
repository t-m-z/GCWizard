/// Schiffe versenken: Bild aus Koordinaten: das Tool.
library;

import 'dart:math';

import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/painter_scene.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'font.dart';
import 'model.dart';

final class BattleshipTool extends CodecTool<BattleshipModel> {
  const BattleshipTool();

  @override
  ToolDefinition get definition => battleshipDefinition;

  @override
  BattleshipModel create(FieldValues values) => (
    input: values.text('input'),
    numbers: values.choice('coordinates') == 'numbers',
    drawing: values.mode == 'encode' && values.choice('source') == 'drawing',
  );

  @override
  Result<ToolOutput> encode(BattleshipModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(BattleshipModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    BattleshipModel model, {
    required bool decrypt,
  }) {
    if (decrypt) return _decode(model);
    final lines = <String>[];
    if (model.drawing) {
      lines.addAll(model.input.split('\n'));
    } else {
      for (final line in model.input.split('\n')) {
        final chars = [
          for (final char in line.split(''))
            if (battleshipFont.containsKey(char))
              char
            else
              ...removeAccents(char).split(''),
        ];
        // Zehn Zeichen je Zeile.
        for (var i = 0; i < chars.length; i += 10) {
          if (lines.isNotEmpty) lines.add('');
          final part = chars.skip(i).take(10).toList();
          for (final char in part) {
            if (!battleshipFont.containsKey(char)) {
              return Err(
                AppException(
                  'error_battleship_char',
                  fields: {'field': 'input', 'char': char},
                ),
              );
            }
          }
          for (var row = 0; row < 9; row++) {
            lines.add(
              ' ${part.map((char) => battleshipFont[char]![row]).join(' ')}',
            );
          }
        }
      }
    }
    return Ok(
      TextOutput(
        [
          for (final (row, line) in lines.indexed)
            for (var column = 0; column < line.length; column++)
              if (line[column].trim().isNotEmpty)
                model.numbers
                    ? '${column + 1},${row + 1}'
                    : '${_letters(column + 1)}${row + 1}',
        ].join(' '),
      ),
    );
  }

  /// Größte Spalte und Zeile.
  static const _max = 999;

  static Result<ToolOutput> _decode(BattleshipModel model) {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    final pattern = model.numbers
        ? RegExp(r'^([0-9A-Z]+),([0-9A-Z]+)$')
        : RegExp(r'^([A-Z]+)([0-9]+)$');
    final points = <(int, int)>{};
    for (final pair
        in model.input
            .toUpperCase()
            .replaceAll(RegExp(r'\s*,\s*'), ',')
            .split(RegExp(r'[\s;]+'))) {
      if (pair.isEmpty) continue;
      final match = pattern.firstMatch(pair);
      if (match == null) {
        return Err(
          AppException(
            'error_battleship_pair',
            fields: {'field': 'input', 'pair': pair},
          ),
        );
      }
      final column = model.numbers ? _number(match[1]!) : _column(match[1]!);
      final row = _number(match[2]!);
      if (column > _max || row > _max) {
        return Err(
          AppException(
            'error_battleship_size',
            fields: {'field': 'input', 'pair': pair, 'max': _max},
          ),
        );
      }
      points.add((column, row));
    }
    // Kommt eine 0 vor, beginnt die Zählung bei 0.
    final first = points.any((p) => p.$1 == 0 || p.$2 == 0) ? 0 : 1;
    var width = 0, height = 0;
    for (final (column, row) in points) {
      width = max(width, column - first + 1);
      height = max(height, row - first + 1);
    }
    bool isSet(int x, int y) => points.contains((x + first, y + first));
    // Punkte nebeneinander werden ein Rechteck, damit keine Fugen entstehen.
    final shapes = <PainterShape>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (!isSet(x, y)) continue;
        final start = x;
        while (isSet(x + 1, y)) {
          x++;
        }
        final (left, right) = (start + 1.0, x + 2.0);
        final (top, bottom) = (y + 1.0, y + 2.0);
        shapes.add(
          PainterPolygon([
            (left, top),
            (right, top),
            (right, bottom),
            (left, bottom),
          ]),
        );
      }
    }
    final text = [
      for (var y = 0; y < height; y++)
        [for (var x = 0; x < width; x++) isSet(x, y) ? '#' : ' '].join(),
    ].join('\n');
    return Ok(
      SectionsOutput([
        (
          labelKey: 'battleship.picture',
          output: SceneOutput(
            [PainterScene(width + 2, height + 2, shapes)],
            name: 'battleship',
            large: true,
            display: '$width × $height',
          ),
        ),
        (
          labelKey: 'battleship.characters',
          output: TextOutput(text, display: '$width × $height'),
        ),
      ]),
    );
  }

  /// Zahl, mit Buchstaben als Ziffern eines 36er-Systems. Zu große Zahlen
  /// zählen als eins über der Grenze.
  static int _number(String digits) {
    final value = digits.contains(RegExp('[A-Z]'))
        ? int.tryParse(digits, radix: 36)
        : int.tryParse(digits);
    return value ?? _max + 1;
  }

  /// Spalte aus Buchstaben wie in einer Tabelle: `A` = 1, `AA` = 27.
  static int _column(String letters) {
    var column = 0;
    for (final unit in letters.codeUnits) {
      column = min(column * 26 + unit - 64, _max + 1);
    }
    return column;
  }

  static String _letters(int column) {
    var letters = '';
    while (column > 0) {
      column--;
      letters = String.fromCharCode(65 + column % 26) + letters;
      column ~/= 26;
    }
    return letters;
  }
}

ToolEntry createEntry() => const ToolEntry(BattleshipTool());
