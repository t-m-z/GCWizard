/// Listen mischen und auslosen: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerListsTool extends CalcTool<RandomizerListsModel> {
  const RandomizerListsTool();

  @override
  ToolDefinition get definition => randomizerListsDefinition;

  @override
  RandomizerListsModel create(FieldValues values) => (
    items: values.text('items'),
    action: values.choice('action'),
    number: values.integer('number'),
    limit: values.integer('limit'),
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerListsModel model, RunContext ctx) {
    final items = SeededRandom(model.seed).shuffle([
      for (final line in model.items.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ]);
    final limit = model.limit == 0 ? items.length : model.limit;
    final groups = switch (model.action) {
      // Reihum verteilt: Die Gruppen sind höchstens um eins verschieden groß.
      'groups' => [
        for (var i = 0; i < model.number && i < items.length; i++)
          [for (var j = i; j < items.length; j += model.number) items[j]]
              .take(limit)
              .toList(),
      ],
      'group_size' => [
        for (var i = 0; i < items.length; i += model.number)
          items.skip(i).take(model.number).toList(),
      ].take(limit).toList(),
      _ => null,
    };
    if (groups == null) {
      final count = model.action == 'draw' ? model.number : items.length;
      return Ok(TextOutput(items.take(count).join('\n')));
    }
    return Ok(
      TableOutput(
        const ['randomizer_lists.group', 'randomizer_lists.members'],
        [
          for (final (i, group) in groups.indexed)
            ['${i + 1}', group.join(', ')],
        ],
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerListsTool());
