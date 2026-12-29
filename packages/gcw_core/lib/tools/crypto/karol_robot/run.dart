/// Robot Karol: das Tool.
library;

import 'dart:math' as math;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/painter_scene.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'karol.dart';
import 'model.dart';

/// Breiter oder höher wird kein Bild.
const _maxSize = 2000;

/// Rand um das Bild, in Feldern.
const _margin = 2;
const _ground = 0xFFE0E0E0;

final class KarolRobotTool extends CodecTool<KarolRobotModel> {
  const KarolRobotTool();

  @override
  ToolDefinition get definition => karolRobotDefinition;

  @override
  KarolRobotModel create(FieldValues values) => (
    input: values.text('input'),
    language: values.mode == 'encode' ? values.choice('language') : 'de',
  );

  @override
  Result<ToolOutput> encode(KarolRobotModel model, RunContext ctx) {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    return writeKarol(model.input, model.language).map((program) {
      final picture = _picture(runKarol(program).cells);
      return SectionsOutput([
        if (picture case Ok(:final value))
          (labelKey: 'karol_robot.picture', output: value),
        (labelKey: 'karol_robot.program', output: TextOutput(program)),
      ]);
    });
  }

  @override
  Result<ToolOutput> decode(KarolRobotModel model, RunContext ctx) {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    final (:cells, :unknown) = runKarol(model.input);
    return _picture(cells).map(
      (picture) => SectionsOutput([
        (labelKey: 'karol_robot.picture', output: picture),
        if (unknown.isNotEmpty)
          (
            labelKey: 'karol_robot.unknown',
            output: TextOutput(unknown.join(' ')),
          ),
      ]),
    );
  }

  static Result<SceneOutput> _picture(Map<(int, int), int> cells) {
    if (cells.isEmpty) return _error('error_karol_robot_empty');
    final columns = cells.keys.map((cell) => cell.$1);
    final rows = cells.keys.map((cell) => cell.$2);
    final left = columns.reduce(math.min), top = rows.reduce(math.min);
    final width = columns.reduce(math.max) - left + 1;
    final height = rows.reduce(math.max) - top + 1;
    if (width > _maxSize || height > _maxSize) {
      return _error('error_karol_robot_size');
    }
    PainterPolygon box(int x, int y, int width, int height, int color) {
      final (l, t) = (x.toDouble(), y.toDouble());
      final (r, b) = (l + width, t + height);
      return PainterPolygon([(l, t), (r, t), (r, b), (l, b)], color: color);
    }

    final sorted = cells.keys.toList()
      ..sort((a, b) => a.$2 != b.$2 ? a.$2 - b.$2 : a.$1 - b.$1);
    final total = (width: width + 2 * _margin, height: height + 2 * _margin);
    final shapes = [box(0, 0, total.width, total.height, _ground)];
    for (var i = 0; i < sorted.length; i++) {
      // Gleiche Felder nebeneinander werden ein Rechteck, ohne Fugen.
      final (x, y) = sorted[i];
      final color = cells[(x, y)]!;
      var length = 1;
      while (cells[(x + length, y)] == color) {
        length++;
      }
      i += length - 1;
      shapes.add(box(x - left + _margin, y - top + _margin, length, 1, color));
    }
    return Ok(
      SceneOutput(
        [PainterScene(total.width.toDouble(), total.height.toDouble(), shapes)],
        name: 'karol_robot',
        large: true,
        display: '$width × $height',
      ),
    );
  }

  static Err<SceneOutput> _error(String code) =>
      Err(AppException(code, fields: const {'field': 'input'}));
}

ToolEntry createEntry() => const ToolEntry(KarolRobotTool());
