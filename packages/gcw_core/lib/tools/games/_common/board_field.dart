/// Gemeinsames der Brettspiele: Text ↔ Kästchen, Farben, Ausgabe.
library;

import '../../../domain/boards/number_board.dart';
import '../../../src/board_input.dart';
import '../../../src/output.dart';
import '../../../src/painter_scene.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';

/// Farben auf dem Brett. Es ist hell wie auf Papier, in jedem Theme.
const boardGiven = 0xFF101820,
    boardSolved = 0xFF1565C0,
    boardWrong = 0xFFD32F2F,
    boardLine = 0xFF101820,
    boardPaper = 0xFFFFFFFF,
    boardSelected = 0xFFFFE082;

/// Mehr Lösungen werden nicht gesucht.
const maxSolutions = 1000;

final _empty = RegExp(r'[.0_*]'), _ignored = RegExp(r'[\s|+\-]');

List<String?> _cells(String text) => [
  for (final rune in text.toUpperCase().runes)
    if (String.fromCharCode(rune) case final char when !_ignored.hasMatch(char))
      _empty.hasMatch(char) ? null : char,
];

/// Alle Zeichen, die auf dem Brett in [text] stehen.
Set<String> signsOn(String text) => _cells(text).nonNulls.toSet();

String _write(NumberBoard board, List<String?> values) {
  final lines = <String>[];
  var start = 0;
  for (final length in board.rows) {
    lines.add(
      values.sublist(start, start += length).map((v) => v ?? '.').join(),
    );
  }
  return lines.join('\n');
}

/// Eingabe für ein Brett mit neun Zeichen.
BoardInput numberBoardInput(
  NumberBoard board,
  List<String> keys,
  PainterScene Function(
    List<String?> values, {
    int? selected,
    int Function(int cell)? colorOf,
  })
  scene,
) {
  final names = [
    for (final (row, length) in board.rows.indexed)
      for (var column = 1; column <= length; column++) 'r${row + 1}c$column',
  ];
  return BoardInput(
    cells: names,
    read: (text) {
      final cells = _cells(text);
      return [
        for (var i = 0; i < names.length; i++)
          i < cells.length ? cells[i] : null,
      ];
    },
    write: (values) => _write(board, values),
    scene: (values, {selected}) {
      final wrong = board.conflicts(values);
      return scene(
        values,
        selected: selected == null ? null : names.indexOf(selected),
        colorOf: (cell) => wrong.contains(cell) ? boardWrong : boardGiven,
      );
    },
    keys: keys,
  );
}

/// Löst das Brett in [text] und zeigt die Lösung mit der Nummer [number].
Future<Result<ToolOutput>> solveNumberBoard(
  RunContext ctx, {
  required String id,
  required NumberBoard board,
  required String text,
  required int number,
  required Result<List<String>> Function(Set<String> used) symbolsOf,
  required PainterScene Function(
    List<String?> values, {
    int? selected,
    int Function(int cell)? colorOf,
  })
  scene,
}) async {
  Err<ToolOutput> error(
    String code, {
    String field = 'board',
    Map<String, Object> more = const {},
  }) => Err(AppException(code, fields: {'field': field, ...more}));

  final given = _cells(text);
  if (given.length != board.peers.length) {
    return error(
      'error_board_cells',
      more: {'count': given.length, 'cells': board.peers.length},
    );
  }
  final List<String> symbols;
  switch (symbolsOf(signsOn(text))) {
    case Ok(:final value):
      symbols = value;
    case Err(error: final failure):
      return Err(failure);
  }
  if (board.conflicts(given).isNotEmpty) return error('error_board_conflict');

  final found = <List<int>>[];
  final numbers = [
    for (final value in given) value == null ? 0 : symbols.indexOf(value) + 1,
  ];
  for (final solution in board.solutions(numbers)) {
    if (solution != null) found.add(solution);
    if (found.length == maxSolutions) break;
    await ctx.checkpoint();
  }
  if (found.isEmpty) return error('error_board_unsolvable');
  if (number > found.length) {
    return error(
      'error_board_number',
      field: 'number',
      more: {'count': found.length},
    );
  }
  final values = [for (final digit in found[number - 1]) symbols[digit - 1]];
  final written = _write(board, values);
  return Ok(
    boardOutput(
      id: id,
      count: found.length,
      max: maxSolutions,
      text: written,
      scene: scene(
        values,
        colorOf: (cell) => given[cell] == null ? boardSolved : boardGiven,
      ),
    ),
  );
}

/// Bild und Text der Lösung. Gibt es mehrere, steht ihre Zahl davor. Mit
/// [stoppedKey] hat die Suche vorzeitig aufgehört; der Text dazu sagt es.
ToolOutput boardOutput({
  required String id,
  required int count,
  required int max,
  required String text,
  required PainterScene scene,
  String? stoppedKey,
}) => SectionsOutput([
  if (count > 1 || stoppedKey != null)
    (
      labelKey: 'board.count',
      output: TextOutput(
        count == max || stoppedKey != null ? '≥ $count' : '$count',
        noticeKey: stoppedKey,
      ),
    ),
  (
    labelKey: 'board.solution',
    output: SceneOutput([scene], name: id, display: '', large: true),
  ),
  (labelKey: 'board.text', output: TextOutput(text)),
]);
