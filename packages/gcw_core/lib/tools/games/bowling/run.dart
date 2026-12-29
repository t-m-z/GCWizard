/// Bowling-Ergebnis aus den Würfen: das Tool.
library;

import 'logic/bowling.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BowlingTool extends CalcTool<BowlingModel> {
  const BowlingTool();

  @override
  ToolDefinition get definition => bowlingDefinition;

  @override
  BowlingModel create(FieldValues values) =>
      (rolls: values.text('rolls'), handicap: values.integer('handicap'));

  @override
  Result<ToolOutput> run(BowlingModel model, RunContext ctx) =>
      parseBowling(model.rolls).map((frames) {
        if (frames.isEmpty) return const TextOutput('');
        final points = framePoints(frames);
        var total = model.handicap;
        return SectionsOutput([
          (
            labelKey: 'bowling.total_score',
            output: NumberOutput(points.fold(total, (sum, p) => sum + p)),
          ),
          (
            labelKey: 'bowling.scoreboard',
            output: TableOutput(
              const [
                'bowling.frame',
                'bowling.frame_rolls',
                'bowling.points',
                'bowling.total',
              ],
              [
                for (final (i, frame) in frames.indexed)
                  [
                    '${i + 1}',
                    frameNotation(frame),
                    '${points[i]}',
                    '${total += points[i]}',
                  ],
              ],
            ),
          ),
        ]);
      });
}

ToolEntry createEntry() => const ToolEntry(BowlingTool());
