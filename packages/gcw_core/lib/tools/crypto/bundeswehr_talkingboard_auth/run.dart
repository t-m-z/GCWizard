/// Authentisieren mit der Sprechtafel der Bundeswehr: das Tool.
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

typedef _Tables = ({TalkingBoard board, List<String> codes, bool typed});

final class BundeswehrTalkingboardAuthTool
    extends CalcTool<BundeswehrTalkingboardAuthModel> {
  const BundeswehrTalkingboardAuthTool();

  @override
  ToolDefinition get definition => bundeswehrTalkingboardAuthDefinition;

  @override
  BundeswehrTalkingboardAuthModel create(FieldValues values) => (
    check: values.choice('task') == 'check',
    callSign: values.text('call_sign').toUpperCase().trim(),
    letter: values.choice('letter').toUpperCase(),
    code: values.text('code'),
    signLetter: values.text('sign_letter').toUpperCase().trim(),
    columns: values.text('columns'),
    rows: values.text('rows'),
    table: values.text('table'),
    seed: values.integer('seed'),
    file: values.optionalFile('file'),
  );

  @override
  Result<ToolOutput> run(
    BundeswehrTalkingboardAuthModel model,
    RunContext ctx,
  ) {
    if (model.callSign.isEmpty) return _error('call_sign', 'call_sign');
    final random = SeededRandom(model.seed);
    return _tables(model, random).flatMap(
      (tables) =>
          model.check ? _check(model, tables) : _create(model, tables, random),
    );
  }

  static Err<T> _error<T>(String code, String field) => Err(
    AppException(
      'error_bundeswehr_talkingboard_auth_$code',
      fields: {'field': field},
    ),
  );

  /// Beim Erstellen ersetzt eine zufällige Tafel, was leer ist. Beim Prüfen
  /// ergäbe das keinen Sinn.
  static Result<_Tables> _tables(
    BundeswehrTalkingboardAuthModel model,
    SeededRandom random,
  ) {
    TalkingBoard? board;
    List<String>? codes;
    if (model.file case final file?) {
      switch (readBoardFile(file)) {
        case Ok(:final value):
          (:board, :codes) = value;
        case Err(:final error):
          return Err(error);
      }
    } else {
      switch (readBoard(model.columns, model.rows)) {
        case Ok(:final value):
          board = value;
        case Err(:final error):
          return Err(error);
      }
    }
    if (codes == null) {
      switch (readAuthCodes(model.table)) {
        case Ok(:final value):
          codes = value;
        case Err(:final error):
          return Err(error);
      }
    }
    if (model.check && board == null) return _error('board', 'columns');
    if (model.check && codes == null) return _error('table', 'table');
    return Ok((
      typed: model.file != null || board == null || codes == null,
      board: board ?? TalkingBoard.random(random),
      codes: codes ?? randomAuthCodes(random),
    ));
  }

  static Result<ToolOutput> _check(
    BundeswehrTalkingboardAuthModel model,
    _Tables tables,
  ) {
    final pairs = readPairs(model.code);
    if (pairs?.length != 3) return _error('code', 'code');
    final signs = [for (final pair in pairs!) tables.board.signOf(pair)];
    final expected = switch (signs.first) {
      final sign? when authRows.contains(sign) => _codeFor(
        tables.codes,
        sign,
        model.letter,
      ),
      _ => null,
    };
    final digits = '${signs[1]}${signs[2]}';
    final correct =
        expected != null &&
        model.callSign.contains(signs.first!) &&
        // Beide Ziffern gelten auch vertauscht.
        (expected == digits || expected == '${signs[2]}${signs[1]}');
    return Ok(
      SectionsOutput([
        (
          labelKey: 'bundeswehr_talkingboard_auth.result',
          output: TableOutput(
            const [
              'bundeswehr_talkingboard_auth.step',
              'bundeswehr_talkingboard_auth.value',
            ],
            [
              [
                'bundeswehr_talkingboard_auth.result',
                correct
                    ? 'bundeswehr_talkingboard_auth.correct'
                    : 'bundeswehr_talkingboard_auth.wrong',
              ],
              [
                'bundeswehr_talkingboard_auth.pairs',
                [
                  for (final (i, pair) in pairs.indexed)
                    '$pair = ${signs[i] ?? '–'}',
                ].join('\n'),
              ],
              [
                'bundeswehr_talkingboard_auth.table_value',
                '${signs.first ?? '–'}${model.letter} = ${expected ?? '–'}',
              ],
            ],
            translatedColumns: const {0, 1},
            sortTranslated: false,
          ),
        ),
        ...boardSections(tables.board, tables.codes, typed: tables.typed),
      ]),
    );
  }

  static Result<ToolOutput> _create(
    BundeswehrTalkingboardAuthModel model,
    _Tables tables,
    SeededRandom random,
  ) {
    final sign = model.signLetter;
    if (sign.length != 1 || !model.callSign.contains(sign)) {
      return _error('sign_letter', 'sign_letter');
    }
    if (!authRows.contains(sign)) return _error('no_row', 'sign_letter');
    final signs = '$sign${_codeFor(tables.codes, sign, model.letter)}'.split(
      '',
    );
    final pairs = [for (final sign in signs) tables.board.pairsOf(sign)];
    return Ok(
      SectionsOutput([
        (
          labelKey: 'bundeswehr_talkingboard_auth.code',
          output: TextOutput(
            [
              for (final choices in pairs)
                choices[random.nextInt(choices.length)],
            ].join(' '),
          ),
        ),
        (
          labelKey: 'bundeswehr_talkingboard_auth.choices',
          output: TextOutput(
            [
              for (final (i, sign) in signs.indexed)
                '$sign: ${pairs[i].join(' ')}',
            ].join('\n'),
          ),
        ),
        ...boardSections(tables.board, tables.codes, typed: tables.typed),
      ]),
    );
  }

  static String _codeFor(List<String> codes, String row, String column) =>
      codes[authRows.indexOf(row) * authColumns.length +
          authColumns.indexOf(column)];
}

ToolEntry createEntry() => const ToolEntry(BundeswehrTalkingboardAuthTool());
