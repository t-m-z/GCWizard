/// Beghilos: das Tool. Es liefert den Text und die Anzeige des Taschenrechners.
library;

import '../../../domain/segment_display/segment_display.dart';
import '../../../domain/segment_display/segment_scene.dart';
import '../../../src/fields.dart';
import '../../../src/key_pad.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../../../domain/segment_display/beghilos.dart';
import 'definition.dart';
import 'model.dart';

final class BeghilosTool extends CodecTool<BeghilosModel> implements HasKeyPad {
  const BeghilosTool();

  /// Ziffern wie auf dem Taschenrechner; beim Verschlüsseln die Buchstaben, für
  /// die es eine Ziffer gibt.
  @override
  KeyPad? keyPad(String field, Map<String, Object?> values) => field != 'input'
      ? null
      : KeyPad([
          for (final row
              in values['mode'] == 'decode'
                  ? const ['789', '456', '123', '0. ']
                  : const ['BEGgH', 'ILOSZ', '. '])
            [
              for (final key in row.split(''))
                key == ' ' ? PadKey.space : PadKey(key),
            ],
        ]);

  @override
  ToolDefinition get definition => beghilosDefinition;

  @override
  BeghilosModel create(FieldValues values) => BeghilosModel(
    values.text('input'),
    nineToSix: values.choice('type') == beghilosNineToSix,
    upsideDown: values.flag('upside_down'),
  );

  @override
  Result<ToolOutput> encode(BeghilosModel model, RunContext ctx) {
    final digits = encodeBeghilos(model.input, nineToSix: model.nineToSix);
    return Ok(_output(digits, digits, model));
  }

  @override
  Result<ToolOutput> decode(BeghilosModel model, RunContext ctx) => Ok(
    _output(
      decodeBeghilos(model.input, nineToSix: model.nineToSix),
      model.input,
      model,
    ),
  );

  static ToolOutput _output(String text, String digits, BeghilosModel model) {
    if (text.isEmpty) return const TextOutput('');
    final displays = encodeSegment(digits, SegmentDisplayType.seven).displays;
    final scenes = [
      for (final lit in displays)
        segmentDisplayScene(SegmentDisplayType.seven, lit),
    ];
    return SectionsOutput([
      (labelKey: 'result', output: TextOutput(text)),
      if (scenes.isNotEmpty)
        (
          labelKey: 'beghilos.display',
          output: SceneOutput(
            model.upsideDown
                ? [for (final s in scenes.reversed) s.upsideDown()]
                : scenes,
            name: 'beghilos',
            display: digits,
          ),
        ),
    ]);
  }
}

ToolEntry createEntry() => const ToolEntry(BeghilosTool());
