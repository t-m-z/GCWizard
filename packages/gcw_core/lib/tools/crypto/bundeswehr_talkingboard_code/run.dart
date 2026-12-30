/// Verschleiern mit der Sprechtafel der Bundeswehr: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../../../domain/talking_board/talking_board.dart';
import 'definition.dart';
import 'model.dart';

typedef _Board = ({TalkingBoard? board, List<String>? codes});

final class BundeswehrTalkingboardCodeTool
    extends CodecTool<BundeswehrTalkingboardCodeModel> {
  const BundeswehrTalkingboardCodeTool();

  @override
  ToolDefinition get definition => bundeswehrTalkingboardCodeDefinition;

  @override
  BundeswehrTalkingboardCodeModel create(FieldValues values) => (
    input: values.text('input'),
    columns: values.text('columns'),
    rows: values.text('rows'),
    seed: values.mode == 'encode' ? values.integer('seed') : null,
    file: values.optionalFile('file'),
  );

  static Result<_Board> _board(BundeswehrTalkingboardCodeModel model) =>
      switch (model.file) {
        final file? => readBoardFile(
          file,
        ).map((saved) => (board: saved.board, codes: saved.codes)),
        null => readBoard(
          model.columns,
          model.rows,
        ).map((board) => (board: board, codes: null)),
      };

  static AppException _error(
    String code,
    String field, [
    Map<String, Object> more = const {},
  ]) => AppException(
    'error_bundeswehr_talkingboard_code_$code',
    fields: {'field': field, ...more},
  );

  /// Etwa jedes vierte Mal steht vor einem Zeichen ein Paar ohne Bedeutung.
  static const _fillers = 4;

  @override
  Result<ToolOutput> encode(
    BundeswehrTalkingboardCodeModel model,
    RunContext ctx,
  ) => _board(model).flatMap((saved) {
    final random = SeededRandom(model.seed!);
    final board = saved.board ?? TalkingBoard.random(random);
    final pairs = <String>[];
    for (final sign
        in model.input.toUpperCase().replaceAll(RegExp(r'\s'), '').split('')) {
      if (sign.isEmpty) continue;
      final choices = board.pairsOf(sign);
      if (choices.isEmpty) return Err(_error('sign', 'input', {'sign': sign}));
      if (random.nextInt(_fillers) == 0) pairs.add(board.fillerPair(random));
      pairs.add(choices[random.nextInt(choices.length)]);
    }
    return Ok(
      _output(
        pairs.join(' '),
        board,
        saved.codes,
        typed: saved.board == null || model.file != null,
      ),
    );
  });

  @override
  Result<ToolOutput> decode(
    BundeswehrTalkingboardCodeModel model,
    RunContext ctx,
  ) => _board(model).flatMap((saved) {
    final board = saved.board;
    if (board == null) return Err(_error('board', 'columns'));
    final pairs = readPairs(model.input);
    if (pairs == null) return Err(_error('pairs', 'input'));
    return Ok(
      _output(
        pairs.map(board.signOf).nonNulls.join(),
        board,
        saved.codes,
        typed: model.file != null,
      ),
    );
  });

  static ToolOutput _output(
    String text,
    TalkingBoard board,
    List<String>? codes, {
    required bool typed,
  }) => SectionsOutput([
    (labelKey: 'bundeswehr_talkingboard_code.input', output: TextOutput(text)),
    // Die Zahlen gehören zum anderen Tool; in der Datei bleiben sie erhalten.
    ...boardSections(board, codes, typed: typed).where(
      (section) =>
          section.labelKey != 'talking_board.auth' &&
          section.labelKey != 'talking_board.table',
    ),
  ]);
}

ToolEntry createEntry() => const ToolEntry(BundeswehrTalkingboardCodeTool());
