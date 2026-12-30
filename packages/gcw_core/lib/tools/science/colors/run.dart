/// Farbräume umrechnen: das Tool.
library;

import '../../../domain/colors/color_spaces.dart';
import '../../../domain/measures/measures.dart';
import '../../../src/painter_scene.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ColorsTool extends CalcTool<ColorsModel> {
  const ColorsTool();

  @override
  ToolDefinition get definition => colorsDefinition;

  @override
  ColorsModel create(FieldValues values) =>
      (space: values.choice('space'), value: values.text('value'));

  @override
  Result<ToolOutput> run(ColorsModel model, RunContext ctx) =>
      readColor(model.space, model.value).map((color) {
        final rounded = color.rounded;
        return SectionsOutput([
          (
            labelKey: 'colors.color',
            output: SceneOutput(
              [
                PainterScene(200, 60, [
                  PainterPolygon(const [
                    (0, 0),
                    (200, 0),
                    (200, 60),
                    (0, 60),
                  ], color: rounded.argb),
                ]),
              ],
              name: 'color',
              display: rounded.hex,
              large: true,
            ),
          ),
          (labelKey: 'colors.space_hex', output: TextOutput(rounded.hex)),
          (
            labelKey: 'colors.spaces',
            output: TableOutput(
              const ['colors.space', 'colors.parts'],
              [
                for (final space in colorSpaces)
                  [
                    'colors.space_${space.id}',
                    space
                        .fromRgb(color)
                        .map((part) => decimalText(part, 5))
                        .join('; '),
                  ],
              ],
              translatedColumns: const {0},
              sortTranslated: false,
            ),
          ),
        ]);
      });

  /// Ähnliche Farben in den Listen suchen.
  @override
  List<OpenToolAction> openActions(ColorsModel model, ToolOutput output) =>
      switch (readColor(model.space, model.value)) {
        Ok(:final value) => [
          for (final id in definition.opensTools)
            OpenToolAction(id, {'search': value.rounded.hex}),
        ],
        Err() => const [],
      };
}

ToolEntry createEntry() => const ToolEntry(ColorsTool());
