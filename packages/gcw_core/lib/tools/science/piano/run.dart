/// Klaviertasten, ihre Namen und Frequenzen: das Tool.
library;

import 'dart:math' as math;

import '../../../domain/music/piano_keys.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PianoTool extends CalcTool<PianoModel> {
  const PianoTool();

  @override
  ToolDefinition get definition => pianoDefinition;

  @override
  PianoModel create(FieldValues values) => (
    by: values.choice('by'),
    value: values.text('value').trim(),
    color: values.choice('color'),
    middleC: int.parse(values.choice('middle_c').substring(1)),
  );

  @override
  Result<ToolOutput> run(PianoModel model, RunContext ctx) {
    final keys = [
      for (final key in model.value == '*' ? pianoKeys : _search(model))
        if (model.color == 'all' || key.isWhite == (model.color == 'white'))
          key,
    ];
    if (keys.isEmpty) {
      return const Err(
        AppException('error_piano_key', fields: {'field': 'value'}),
      );
    }
    if (keys.length == 1) return Ok(_details(keys.single, model.middleC));
    final column = const {'number', 'frequency'}.contains(model.by)
        ? 'scientific'
        : model.by;
    return Ok(
      TableOutput(
        ['piano.number', 'piano.by_$column', 'piano.by_frequency'],
        [
          for (final key in keys)
            [key.number, _name(key, column, model.middleC), _frequency(key)],
        ],
      ),
    );
  }

  static String _frequency(PianoKey key) => key.frequency.toStringAsFixed(5);

  static String _name(PianoKey key, String by, int middleC) => switch (by) {
    'scientific' => key.scientific,
    'helmholtz' => key.helmholtz,
    'german' => key.german,
    'italian' => key.italian,
    _ => '${key.midi(middleC) ?? ''}',
  };

  static Iterable<PianoKey> _search(PianoModel model) {
    if (model.by == 'frequency') {
      final value = double.tryParse(model.value.replaceFirst(',', '.'));
      if (value == null || value <= 0) return const [];
      // Die nächste Taste, höchstens einen halben Halbton daneben.
      return pianoKeys
          .where(
            (key) =>
                (12 * math.log(value / key.frequency) / math.ln2).abs() <= 0.5,
          )
          .take(1);
    }
    if (model.by == 'number') {
      return pianoKeys.where(
        (key) =>
            key.number == model.value ||
            RegExp(r'-?\d+')
                .allMatches(key.number)
                .any((m) => m[0] == model.value),
      );
    }
    // Groß und klein unterscheidet nur bei Helmholtz und auf Deutsch die
    // Oktave.
    final strict = model.by == 'helmholtz' || model.by == 'german';
    String fold(String text) => strict ? text : text.toLowerCase();
    final wanted = fold(
      model.value
          .replaceAll('#', '♯')
          .replaceAll(RegExp("['’´]"), '′')
          .replaceAll(',', '͵'),
    );
    return pianoKeys.where((key) {
      final name = fold(_name(key, model.by, model.middleC));
      return name == wanted || name.split('/').contains(wanted);
    });
  }

  static ToolOutput _details(PianoKey key, int middleC) => TableOutput(
    const ['piano.property', 'piano.text'],
    [
      ['piano.number', key.number],
      ['piano.color', key.isWhite ? 'piano.color_white' : 'piano.color_black'],
      ['piano.by_frequency', _frequency(key)],
      for (final by in const [
        'scientific',
        'helmholtz',
        'german',
        'italian',
        'midi',
      ])
        ['piano.by_$by', _name(key, by, middleC)],
      ['piano.octave', 'piano.octave_${key.octave}'],
      if (key.nickname case final nickname?) ['piano.nickname', nickname],
    ],
    translatedColumns: const {0, 1},
    sortTranslated: false,
  );
}

ToolEntry createEntry() => const ToolEntry(PianoTool());
