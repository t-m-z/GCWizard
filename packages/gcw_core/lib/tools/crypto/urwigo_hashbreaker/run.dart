/// Antworten zu Hashwerten aus Urwigo-Cartridges: das Tool.
library;

import '../../../domain/wherigo/urwigo.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UrwigoHashbreakerTool extends CodecTool<UrwigoHashbreakerModel> {
  const UrwigoHashbreakerTool();

  @override
  ToolDefinition get definition => urwigoHashbreakerDefinition;

  @override
  UrwigoHashbreakerModel create(FieldValues values) => (
    text: values.mode == 'encode' ? values.text('text') : '',
    hash: values.mode == 'decode' ? values.integer('hash') : 0,
  );

  @override
  Result<ToolOutput> encode(UrwigoHashbreakerModel model, RunContext ctx) =>
      Ok(NumberOutput(urwigoHash(model.text)));

  @override
  Future<Result<ToolOutput>> decode(
    UrwigoHashbreakerModel model,
    RunContext ctx,
  ) async => Ok(
    TableOutput(
      const ['urwigo_hashbreaker.kind', 'urwigo_hashbreaker.answer'],
      [
        [
          'urwigo_hashbreaker.letters',
          await findUrwigoAnswer(
                model.hash,
                'abcdefghijklmnopqrstuvwxyz',
                5,
                ctx.checkpoint,
              ) ??
              '–',
        ],
        [
          'urwigo_hashbreaker.digits',
          await findUrwigoAnswer(model.hash, '0123456789', 7, ctx.checkpoint) ??
              '–',
        ],
      ],
      translatedColumns: const {0},
      sortTranslated: false,
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(UrwigoHashbreakerTool());
