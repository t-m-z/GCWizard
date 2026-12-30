/// Ziffern mit Steuertasten zeichnen: das Tool.
library;

import '../../../domain/optical_telegraphs/display_code.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import '../../../domain/stroke_codes/wasd.dart';
import 'model.dart';

/// Ab so vielen Strichen ist ein einzelner Weg ein Bild und keine Ziffer.
const _drawing = 16;

final class WasdTool extends CodecTool<WasdModel> {
  const WasdTool();

  @override
  ToolDefinition get definition => wasdDefinition;

  @override
  WasdModel create(FieldValues values) => (
    input: values.text('input'),
    keySet: values.choice('keys'),
    ownKeys: values.text('own_keys'),
    seed: values.mode == 'encode' ? values.integer('seed') : null,
  );

  @override
  Result<ToolOutput> encode(WasdModel model, RunContext ctx) {
    final digits = model.input.replaceAll(RegExp(r'\s'), '');
    if (RegExp('[^0-9]').firstMatch(digits) case final match?) {
      return Err(
        AppException(
          'error_wasd_digit',
          fields: {'field': 'input', 'sign': match[0]!},
        ),
      );
    }
    return wasdKeysOf(model).map((keys) {
      final random = SeededRandom(model.seed!);
      final paths = [
        for (final digit in digits.split(''))
          if (digit.isNotEmpty) _pick(wasdPaths[int.parse(digit)], random),
      ];
      return _output(
        paths.map((path) => wasdKeys(path, keys)).join(' '),
        paths,
      );
    });
  }

  @override
  Result<ToolOutput> decode(WasdModel model, RunContext ctx) =>
      wasdKeysOf(model).map((keys) {
        final paths = wasdWords(model.input, keys);
        return _output(
          [for (final path in paths) wasdDigit(path) ?? unknownDisplay].join(),
          paths,
        );
      });

  static String _pick(List<String> paths, SeededRandom random) =>
      paths[random.nextInt(paths.length)];

  static ToolOutput _output(String text, List<String> paths) => paths.isEmpty
      ? const TextOutput('')
      : SectionsOutput([
          (labelKey: 'result', output: TextOutput(text)),
          (
            labelKey: 'wasd.drawing',
            output: SceneOutput(
              [for (final path in paths) wasdScene(path)],
              name: 'wasd',
              display: text,
              large: paths.length == 1 && paths.single.length > _drawing,
            ),
          ),
        ]);
}

ToolEntry createEntry() => const ToolEntry(WasdTool());
