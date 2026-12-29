/// Buchstaben in Scrabble-Werte oder -Häufigkeiten.
library;

import '../../../domain/crosstotals/output.dart';
import '../../../domain/scrabble/scrabble.dart';
import '../../../domain/scrabble/sets.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ScrabbleTool extends CalcTool<ScrabbleModel> {
  const ScrabbleTool();

  @override
  ToolDefinition get definition => scrabbleDefinition;

  @override
  ScrabbleModel create(FieldValues values) => (
    input: values.text('input'),
    version: values.choice('version'),
    frequency: values.choice('show') == 'frequency',
    sums: values.flag('sums'),
    groups: values.choice('calculation') == 'groups',
    breakAtBlank: values.flag('break_at_blank'),
  );

  @override
  Result<ToolOutput> run(ScrabbleModel model, RunContext ctx) {
    final set = scrabbleSets[model.version]!;
    final tiles = scrabbleTiles(model.input, set);
    int number(Tile tile) => model.frequency ? tile.$2 : tile.$1;

    final text = TextOutput(
      [
        for (final part in tiles)
          part.tile == null ? '□' : '${number(part.tile!)}',
      ].join(' '),
    );
    if (!model.sums) return Ok(text);

    // Wortgruppen enden bei Zeichen ohne Stein.
    bool breaks(TilePart part) =>
        part.tile == null || (model.breakAtBlank && part.tile!.$1 == 0);
    final groups = model.groups ? _split(tiles, breaks) : [tiles];
    return Ok(
      SectionsOutput([
        (labelKey: 'scrabble.result', output: text),
        ...crosstotalSections([
          for (final group in groups)
            CrosstotalGroup([
              for (final part in group)
                if (part.tile != null) number(part.tile!),
            ], text: _caseless(group.map((part) => part.text).join(), set)),
        ], CrosstotalKind.letters),
      ]),
    );
  }

  String _caseless(String text, ScrabbleSet set) =>
      set.caseSensitive ? text : text.toUpperCase();

  List<List<TilePart>> _split(
    List<TilePart> tiles,
    bool Function(TilePart) breaks,
  ) {
    final groups = <List<TilePart>>[[]];
    for (final part in tiles) {
      if (!breaks(part)) {
        groups.last.add(part);
      } else if (groups.last.isNotEmpty) {
        groups.add([]);
      }
    }
    if (groups.last.isEmpty) groups.removeLast();
    return groups;
  }
}

ToolEntry createEntry() => const ToolEntry(ScrabbleTool());
