/// Zufällige Farbe: das Tool.
library;

import '../../../domain/colors/colors.dart';
import '../../../src/painter_scene.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerColorTool extends CalcTool<RandomizerColorModel> {
  const RandomizerColorTool();

  @override
  ToolDefinition get definition => randomizerColorDefinition;

  @override
  RandomizerColorModel create(FieldValues values) =>
      (seed: values.integer('seed'));

  @override
  Result<ToolOutput> run(RandomizerColorModel model, RunContext ctx) {
    final random = SeededRandom(model.seed);
    final color = RgbColor(
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'randomizer_color.color',
          output: SceneOutput(
            [
              PainterScene(200, 100, [
                PainterPolygon(const [
                  (0, 0),
                  (200, 0),
                  (200, 100),
                  (0, 100),
                ], color: color.argb),
              ]),
            ],
            name: 'color',
            display: color.hex,
            large: true,
          ),
        ),
        (labelKey: 'randomizer_color.hex', output: TextOutput(color.hex)),
        (labelKey: 'randomizer_color.rgb', output: TextOutput(color.rgb)),
        (labelKey: 'randomizer_color.cmyk', output: TextOutput(color.cmyk)),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerColorTool());
