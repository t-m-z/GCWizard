/// Noten, Instrumente und Schlagzeug nach MIDI: das Tool.
library;

import '../../../domain/music/piano_keys.dart';
import 'logic/general_midi.dart';
import '../../../domain/sounds/tones.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class MidiTool extends CalcTool<MidiModel> {
  const MidiTool();

  @override
  ToolDefinition get definition => midiDefinition;

  @override
  MidiModel create(FieldValues values) =>
      (show: values.choice('show'), search: values.text('search').trim());

  @override
  Result<ToolOutput> run(MidiModel model, RunContext ctx) {
    final output = switch (model.show) {
      'instruments' => _sounds(generalMidiInstruments, 1, model.search),
      'percussion' => _sounds(
        generalMidiPercussion,
        firstPercussionNote,
        model.search,
      ),
      _ => _notes(model.search),
    };
    return output == null
        ? const Err(
            AppException('error_midi_nothing', fields: {'field': 'search'}),
          )
        : Ok(output);
  }

  static ToolOutput? _sounds(List<String> names, int first, String search) {
    final text = search.toLowerCase();
    final rows = [
      for (final (i, name) in names.indexed)
        if (text == '*' ||
            text == '${first + i}' ||
            name.toLowerCase().contains(text))
          ['${first + i}', name],
    ];
    return rows.isEmpty
        ? null
        : TableOutput(const ['midi.number', 'midi.sound'], rows);
  }

  static ToolOutput? _notes(String search) {
    final wanted = search
        .replaceAll('#', '♯')
        .replaceAll(RegExp("['’´]"), '′')
        .replaceAll(',', '͵');
    bool matches(PianoKey key) =>
        wanted == '*' ||
        '${key.midi(4)}' == wanted ||
        [
          key.german,
          key.helmholtz,
        ].any((name) => name.split('/').contains(wanted)) ||
        // Hier unterscheidet groß und klein keine Oktave.
        [key.scientific, key.italian].any(
          (name) =>
              name.toLowerCase().split('/').contains(wanted.toLowerCase()),
        );
    final keys = midiKeys.where(matches).toList();
    if (keys.isEmpty) return null;
    if (keys.length > 1) {
      return TableOutput(
        const ['midi.number', 'midi.scientific', 'midi.german'],
        [
          for (final key in keys)
            ['${key.midi(4)}', key.scientific, key.german],
        ],
      );
    }
    final key = keys.single;
    final details = TableOutput(
      const ['midi.property', 'midi.value'],
      [
        ['midi.number', '${key.midi(4)}'],
        ['midi.color', key.isWhite ? 'midi.color_white' : 'midi.color_black'],
        ['midi.frequency', key.frequency.toStringAsFixed(5)],
        ['midi.scientific', key.scientific],
        ['midi.helmholtz', key.helmholtz],
        ['midi.german', key.german],
        ['midi.italian', key.italian],
        if (key.position >= 1 && key.position <= 88)
          ['midi.piano', '${key.position}'],
        if (key.position >= _firstOfKeyboard &&
            key.position < _firstOfKeyboard + 61)
          ['midi.keyboard', '${key.position - _firstOfKeyboard + 1}'],
      ],
      translatedColumns: const {0, 1},
      sortTranslated: false,
    );
    return SectionsOutput([
      (labelKey: 'midi.note', output: details),
      (
        labelKey: 'midi.sound',
        output: BinaryOutput(
          pluckedWav(key.frequency),
          mime: 'audio/wav',
          name: 'note${key.midi(4)}.wav',
        ),
      ),
    ]);
  }

  /// Ein Keyboard mit 61 Tasten beginnt beim großen C.
  static const _firstOfKeyboard = 16;
}

ToolEntry createEntry() => const ToolEntry(MidiTool());
