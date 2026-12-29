/// Töne als Gitarrengriffe und zurück: das Tool.
library;

import '../../../domain/music/notes.dart';
import '../../../domain/randomizer/seeded_random.dart';
import 'logic/tabs.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class GuitarstringsTool extends CodecTool<GuitarstringsModel> {
  const GuitarstringsTool();

  @override
  ToolDefinition get definition => guitarstringsDefinition;

  @override
  GuitarstringsModel create(FieldValues values) => (
    input: values.text('input'),
    seed: values.mode == 'encode' ? values.integer('seed') : null,
  );

  @override
  Result<ToolOutput> encode(GuitarstringsModel model, RunContext ctx) {
    final random = SeededRandom(model.seed!);
    final frets = <Fret>[];
    final missing = <String>{};
    for (final letter in model.input.toLowerCase().split('')) {
      final tone = _letters[letter];
      if (tone == null) {
        if (letter.trim().isNotEmpty) missing.add(letter);
        continue;
      }
      final places = fretsOf(tone);
      frets.add(places[random.nextInt(places.length)]);
    }
    if (frets.isEmpty) {
      return const Err(
        AppException('error_guitarstrings_letters', fields: {'field': 'input'}),
      );
    }
    return Ok(
      SectionsOutput([
        (labelKey: 'guitarstrings.tabs', output: TextOutput(writeTabs(frets))),
        if (missing.isNotEmpty)
          (
            labelKey: 'guitarstrings.missing',
            output: TextOutput(missing.join(' ')),
          ),
      ]),
    );
  }

  @override
  Result<ToolOutput> decode(GuitarstringsModel model, RunContext ctx) {
    final frets = readTabs(model.input);
    if (frets == null) {
      return const Err(
        AppException('error_guitarstrings_tabs', fields: {'field': 'input'}),
      );
    }
    // Halbtöne heißen wie in der alten App nach dem erhöhten Ton.
    String names(List<String> notes) =>
        [for (final fret in frets) notes[toneOf(fret)].split('/').first]
            .join(' ');
    return Ok(
      SectionsOutput([
        (
          labelKey: 'guitarstrings.german',
          output: TextOutput(names(germanNotes)),
        ),
        (
          labelKey: 'guitarstrings.english',
          output: TextOutput(names(scientificNotes)),
        ),
      ]),
    );
  }

  /// B und H stehen beide für den Ton unter C, wie in der alten App.
  static const _letters = {
    'c': 0,
    'd': 2,
    'e': 4,
    'f': 5,
    'g': 7,
    'a': 9,
    'b': 11,
    'h': 11,
  };
}

ToolEntry createEntry() => const ToolEntry(GuitarstringsTool());
