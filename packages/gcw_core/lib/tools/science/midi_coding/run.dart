/// Text als Noten nach MIDI: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/grand_staff.dart';
import 'logic/note_names.dart';
import 'model.dart';

final class MidiCodingTool extends CodecTool<MidiCodingModel> {
  const MidiCodingTool();

  /// Mehr Noten stehen nicht mehr im Notenblatt.
  static const maxDrawn = 200;

  @override
  ToolDefinition get definition => midiCodingDefinition;

  @override
  MidiCodingModel create(FieldValues values) => (
    input: values.text('input'),
    naming: NoteNaming.values.byName(values.choice('naming')),
  );

  @override
  Result<ToolOutput> encode(MidiCodingModel model, RunContext ctx) {
    final notes = model.input.runes.toList();
    for (final note in notes) {
      if (note > 127) {
        return Err(
          AppException(
            'error_midi_coding_sign',
            fields: {'field': 'input', 'sign': String.fromCharCode(note)},
          ),
        );
      }
    }
    return Ok(
      _output(
        notes,
        notes.map((note) => noteName(note, model.naming)).join(' '),
      ),
    );
  }

  @override
  Result<ToolOutput> decode(MidiCodingModel model, RunContext ctx) {
    final notes = <int>[];
    for (final name in model.input.split(RegExp(r'\s+'))) {
      if (name.isEmpty) continue;
      final note = noteNumber(name, model.naming);
      if (note == null) {
        return Err(
          AppException(
            'error_midi_coding_note',
            fields: {'field': 'input', 'note': name},
          ),
        );
      }
      notes.add(note);
    }
    return Ok(_output(notes, String.fromCharCodes(notes)));
  }

  ToolOutput _output(List<int> notes, String text) =>
      notes.isEmpty || notes.length > maxDrawn
      ? TextOutput(text)
      : SectionsOutput([
          (labelKey: 'midi_coding.result', output: TextOutput(text)),
          (
            labelKey: 'midi_coding.sheet',
            output: SceneOutput(
              staffLines(notes),
              name: definition.id,
              display: '',
              large: true,
            ),
          ),
        ]);
}

ToolEntry createEntry() => const ToolEntry(MidiCodingTool());
