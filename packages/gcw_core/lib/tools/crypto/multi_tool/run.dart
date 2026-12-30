/// Multitool: alle gewählten Decoder laufen über dieselbe Eingabe (EXT-016).
library;

import '../../../src/coords.dart';
import '../../../src/fields.dart';
import '../../../src/multitool.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'members.dart';
import 'members_data.dart';
import 'model.dart';

final class MultiTool extends CalcTool<MultiToolModel> {
  const MultiTool();

  @override
  ToolDefinition get definition => multiToolDefinition;

  @override
  MultiToolModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    decoders: values.text('decoders'),
    ellipsoid: values.ellipsoid('ellipsoid'),
  );

  @override
  Future<Result<ToolOutput>> run(MultiToolModel model, RunContext ctx) async {
    final List<MultiToolInstance> entries;
    switch (_entries(model.decoders)) {
      case Ok(:final value):
        entries = value;
      case Err(:final error):
        return Err(error);
    }
    if (model.input.isEmpty) return const Ok(SectionsOutput([]));
    final texts = <Map<String, Object?>>[];
    final images = <({String labelKey, ToolOutput output})>[];
    for (final (i, entry) in entries.indexed) {
      await ctx.checkpoint();
      ctx.progress(i, entries.length);
      if (!_applies(entry.member.key, model.key)) continue;
      // `!` ist sicher: Der Konsistenztest garantiert eine Funktion je Decoder.
      final output = await multiToolDecoders[entry.member.id]!(
        DecoderCall(
          model.input,
          model.key,
          entry.values,
          ctx,
          ellipsoid: model.ellipsoid,
        ),
      );
      switch (output) {
        case null:
          break;
        case SceneOutput() || BinaryOutput():
          images.add((labelKey: entry.member.choice.labelKey, output: output));
        // Der Text ist für Kopie und Server; die App zeigt die Koordinate im
        // Format der Einstellungen.
        case CoordinateOutput(:final coordinate):
          texts.add({
            'decoder': entry.member.id,
            'options': entry.values,
            'text': _coordinateText(coordinate, ctx),
            'latitude': coordinate.latitude,
            'longitude': coordinate.longitude,
          });
        // Unveränderter Text sagt nichts: Zahlen ergäben sonst allein 25-mal
        // dasselbe durch die Rotationen.
        case ToolOutput(:final display)
            when display.trim().isNotEmpty &&
                display.trim() != model.input.trim():
          texts.add({
            'decoder': entry.member.id,
            'options': entry.values,
            'text': display.trimRight(),
          });
        case _:
          break;
      }
    }
    final lines = [
      for (final {'decoder': id, 'options': options, 'text': text} in texts)
        '${[id, ...(options! as Map<String, Object>).values].join(' ')}: $text',
    ].join('\n');
    return Ok(
      SectionsOutput([
        if (texts.isNotEmpty)
          (
            labelKey: 'multi_tool.results',
            output: CustomOutput(
              kind: 'decodings',
              data: {'decodings': texts},
              copy: lines,
            ),
          ),
        ...images,
      ]),
    );
  }
}

/// In Grad und Minuten mit drei Nachkommastellen, wie beim Geocaching üblich.
String _coordinateText(Coordinate point, RunContext ctx) {
  final format = ctx.catalogs.coordinateFormats.firstWhere(
    (format) => format.key == 'coords_dmm',
  );
  double rounded(double degrees) => (degrees * 60000).round() / 60000;
  return format
      .format(
        Coordinate(rounded(point.latitude), rounded(point.longitude)),
        format.options(),
      )
      .replaceAll('\n', ' ');
}

/// Ohne Schlüssel entfallen die Decoder, die einen brauchen; mit Schlüssel
/// alle, die ihn nicht verwenden.
bool _applies(DecoderKey member, String key) => switch (member) {
  DecoderKey.none => key.isEmpty,
  DecoderKey.optional => true,
  DecoderKey.required => key.isNotEmpty,
};

Result<List<MultiToolInstance>> _entries(String text) {
  if (text.trim().isEmpty) return Ok(standardInstances(multiToolMembers));
  final entries = <MultiToolInstance>[];
  for (final line in text.split('\n')) {
    if (line.trim().isEmpty) continue;
    final entry = MultiToolInstance.read(line, multiToolMembers);
    if (entry == null) {
      return Err(
        AppException(
          'error_choice_unknown',
          fields: {'field': 'decoders', 'value': line.trim()},
        ),
      );
    }
    entries.add(entry);
  }
  return Ok(entries);
}

ToolEntry createEntry() => const ToolEntry(MultiTool());
