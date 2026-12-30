/// Playfair-Chiffre: Buchstabenpaare im Quadrat: das Tool.
library;

import '../../../domain/letter_square/playfair.dart';
import '../../../domain/letter_square/letter_square.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PlayfairTool extends CodecTool<PlayfairModel> {
  const PlayfairTool();

  @override
  ToolDefinition get definition => playfairDefinition;

  @override
  PlayfairModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    merge: values.choice('merge'),
  );

  @override
  Result<ToolOutput> encode(PlayfairModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(PlayfairModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(PlayfairModel model, {required bool decrypt}) {
    final square = playfairSquare(model.key, model.merge);
    return Ok(
      squareResult(
        playfair(model.input, square, decrypt: decrypt),
        square.grid('12345', '12345'),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(PlayfairTool());
