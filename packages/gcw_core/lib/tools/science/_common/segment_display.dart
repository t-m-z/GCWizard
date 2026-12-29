/// Segmentanzeigen mit 7, 14 und 16 Segmenten: Text ↔ Segmente (ARC-027).
library;

import '../../../domain/segment_display/display_output.dart';
import '../../../domain/segment_display/segment_display.dart';
import '../../../domain/segment_display/segment_scene.dart';
import '../../../domain/segment_display/segments.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';

typedef SegmentDisplayModel = ({String input, SegmentDisplayType type});

/// Was die drei Anzeigen gemeinsam haben.
mixin SegmentDisplayTool on CodecTool<SegmentDisplayModel>
    implements HasDisplayInput {
  /// Beschriftungen nach der ID der Auswahl `labels`.
  Map<String, SegmentDisplayType> get types;

  @override
  SegmentDisplayModel create(FieldValues values) => (
    input: values.text(values.mode == 'encode' ? 'input' : 'segments'),
    type: types[values.choice('labels')]!,
  );

  @override
  DisplayInput displayInput(Map<String, Object?> values) {
    final type = types[values['labels']] ?? types.values.first;
    return segmentDisplayInput(
      resolveSegmentType(values['segments']?.toString() ?? '', type),
    );
  }

  @override
  Result<ToolOutput> encode(SegmentDisplayModel model, RunContext ctx) {
    final type = resolveSegmentType('', model.type);
    final displays = encodeSegment(model.input, type.base);
    return Ok(
      _output(
        displays,
        type,
        codes: [
          for (final name in mapToVariant(displays, type).names)
            name.isEmpty ? emptyDisplay : name,
        ].join(' '),
      ),
    );
  }

  @override
  Result<ToolOutput> decode(SegmentDisplayModel model, RunContext ctx) {
    final type = resolveSegmentType(model.input, model.type);
    final displays = <List<String>>[];
    final text = StringBuffer();
    // `-` allein ist eine dunkle Anzeige; alles andere trennt nur.
    for (final (i, part) in model.input.split(_dark).indexed) {
      if (i > 0) {
        displays.add(const []);
        text.write(' ');
      }
      final read = decodeSegment(part, type);
      displays.addAll(read.displays);
      text.write(read.text);
    }
    return Ok(_output(Segments(displays), type, text: '$text'));
  }

  ToolOutput _output(
    Segments segments,
    SegmentDisplayType type, {
    String? text,
    String? codes,
  }) => displayOutput(
    segments.displays,
    scene: (lit) => segmentDisplayScene(type, lit),
    name: definition.id,
    text: text,
    codes: codes,
  );
}

final _dark = RegExp(r'(?<=^|\s)-(?=\s|$)');
