/// Noten: das Tool.
library;

import '../../../domain/optical_telegraphs/display_code.dart';
import '../../../domain/segment_display/display_output.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/notes.dart';
import 'logic/staff.dart';
import 'model.dart';

final class MusicNotesTool extends CodecTool<MusicNotesModel>
    implements HasDisplayInput {
  const MusicNotesTool();

  @override
  ToolDefinition get definition => musicNotesDefinition;

  @override
  MusicNotesModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      clef: Clef.values.byName(values.choice('clef')),
      german: encode && values.choice('naming') == 'german',
      input: values.text(encode ? 'input' : 'segments'),
    );
  }

  @override
  DisplayInput displayInput(Map<String, Object?> values) =>
      staffInput(Clef.values.asNameMap()[values['clef']] ?? Clef.treble);

  @override
  Result<ToolOutput> encode(MusicNotesModel model, RunContext ctx) {
    final displays = <Set<String>>[];
    for (final token in noteTokens(model.input)) {
      final note = readNote(
        token,
        german: model.german,
        octave: model.clef.octave,
      );
      final segments = note == null ? null : segmentsOfNote(model.clef, note);
      if (segments == null) {
        return Err(
          AppException(
            note == null
                ? 'error_music_notes_unknown'
                : 'error_music_notes_range',
            fields: {'field': 'input', 'note': token},
          ),
        );
      }
      displays.add(segments);
    }
    return Ok(_output(model.clef, displays));
  }

  @override
  Result<ToolOutput> decode(MusicNotesModel model, RunContext ctx) =>
      readDisplays(
        staffInput(model.clef),
        model.input,
      ).map((displays) => _output(model.clef, displays));

  ToolOutput _output(Clef clef, List<Set<String>> displays) {
    if (displays.isEmpty) return const TextOutput('');
    final notes = [
      for (final display in displays) noteOfSegments(clef, display),
    ];
    String names(String Function(Note note) nameOf) =>
        [for (final note in notes) note == null ? unknownDisplay : nameOf(note)]
            .join(' ');
    return SectionsOutput([
      for (final (labelKey, nameOf) in [
        ('music_notes.german', germanName),
        ('music_notes.english', englishName),
        ('music_notes.italian', italianName),
        ('music_notes.octaves', scientificName),
      ])
        (labelKey: labelKey, output: TextOutput(names(nameOf))),
      (
        labelKey: 'display.signs',
        output: SceneOutput(
          staffScenes(clef, displays),
          name: definition.id,
          display: names(scientificName),
        ),
      ),
    ]);
  }
}

ToolEntry createEntry() => const ToolEntry(MusicNotesTool());
