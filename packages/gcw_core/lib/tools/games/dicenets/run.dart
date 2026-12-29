/// Netze sechsseitiger Würfel: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/painter_scene.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Breite der Linien, gemessen an der Kante des Würfels.
const _line = 0.08;
const _dark = 0xFF101820, _light = 0xFFFFFFFF;

final class DicenetsTool extends CalcTool<DicenetsModel> {
  const DicenetsTool();

  @override
  ToolDefinition get definition => dicenetsDefinition;

  @override
  DicenetsModel create(FieldValues values) =>
      (leftHanded: values.choice('die') == 'left');

  @override
  Result<ToolOutput> run(DicenetsModel model, RunContext ctx) {
    final (top, bottom) = model.leftHanded ? (4, 3) : (3, 4);
    final faces = [
      (1, 0, top),
      (0, 1, 6),
      (1, 1, 5),
      (2, 1, 1),
      (3, 1, 2),
      (1, 2, bottom),
    ];
    return Ok(
      SceneOutput(
        [
          PainterScene(4 + _line, 3 + _line, [
            for (final (x, y, _) in faces)
              _square(x.toDouble(), y.toDouble(), 1 + _line, _dark),
            for (final (x, y, number) in faces) ...[
              _square(x + _line, y + _line, 1 - _line, _light),
              PainterText(
                x + (1 + _line) / 2,
                y + (1 + _line) / 2,
                '$number',
                size: 0.7,
                color: _dark,
              ),
            ],
          ]),
        ],
        name: 'dicenets',
        large: true,
        display: '  $top\n6 5 1 2\n  $bottom',
      ),
    );
  }

  static PainterPolygon _square(double x, double y, double side, int color) =>
      PainterPolygon([
        (x, y),
        (x + side, y),
        (x + side, y + side),
        (x, y + side),
      ], color: color);
}

ToolEntry createEntry() => const ToolEntry(DicenetsTool());
