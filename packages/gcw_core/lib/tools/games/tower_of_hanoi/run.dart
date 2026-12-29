/// Züge der Türme von Hanoi: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// So viele Scheiben, dass jede in der Tabelle eine Ziffer hat.
const _maxShown = 9;

final class TowerOfHanoiTool extends CalcTool<TowerOfHanoiModel> {
  const TowerOfHanoiTool();

  @override
  ToolDefinition get definition => towerOfHanoiDefinition;

  @override
  TowerOfHanoiModel create(FieldValues values) =>
      (discs: values.integer('discs'));

  @override
  Result<ToolOutput> run(TowerOfHanoiModel model, RunContext ctx) => Ok(
    SectionsOutput([
      (
        labelKey: 'tower_of_hanoi.count',
        output: TextOutput('${(BigInt.one << model.discs) - BigInt.one}'),
      ),
      if (model.discs <= _maxShown)
        (
          labelKey: 'tower_of_hanoi.moves',
          output: TableOutput(
            const [
              'tower_of_hanoi.move',
              'tower_of_hanoi.path',
              'tower_of_hanoi.towers',
            ],
            [
              for (final (i, move) in _moves(model.discs).indexed)
                ['${i + 1}', ...move],
            ],
          ),
        ),
    ]),
  );

  /// Je Zug: Scheibe mit Weg und die drei Türme danach.
  static List<List<String>> _moves(int discs) {
    final towers = [
      [for (var disc = discs; disc > 0; disc--) disc],
      <int>[],
      <int>[],
    ];
    final moves = <List<String>>[];
    void moveTower(int height, int from, int to, int other) {
      if (height == 0) return;
      moveTower(height - 1, from, other, to);
      towers[to].add(towers[from].removeLast());
      moves.add([
        '$height: ${from + 1} → ${to + 1}',
        [for (final tower in towers) tower.isEmpty ? '–' : tower.join()]
            .join(' | '),
      ]);
      moveTower(height - 1, other, to, from);
    }

    moveTower(discs, 0, 2, 1);
    return moves;
  }
}

ToolEntry createEntry() => const ToolEntry(TowerOfHanoiTool());
