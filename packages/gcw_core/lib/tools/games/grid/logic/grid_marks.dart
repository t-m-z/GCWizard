/// Was auf dem Gitter gezeichnet ist, als Text wie `R3.4 R5.6 / B1.1`: Farbe,
/// Spalte und Reihe; `/` beendet eine Linie.
library;

typedef GridMark = ({String color, int column, int row, bool endsLine});

/// Buchstaben der Farben im Text.
const markLetters = {
  'red': 'R',
  'yellow': 'Y',
  'blue': 'B',
  'green': 'G',
  'black': 'K',
  'white': 'W',
};

final _mark = RegExp(r'^([RYBGKW])(\d{1,3})\.(\d{1,3})(/?)$');

/// Liest den Text; [unknown] sind Teile, die keine Markierung sind.
({List<GridMark> marks, List<String> unknown}) readMarks(String text) {
  final marks = <GridMark>[], unknown = <String>[];
  final parts = text
      .toUpperCase()
      .replaceAll(RegExp(r'\s*/'), '/')
      .split(RegExp(r'[\s,;]+'));
  for (final part in parts) {
    if (part.isEmpty) continue;
    if (_mark.firstMatch(part) case final match?) {
      marks.add((
        color: match[1]!,
        column: int.parse(match[2]!),
        row: int.parse(match[3]!),
        endsLine: match[4] == '/',
      ));
    } else {
      unknown.add(part);
    }
  }
  return (marks: marks, unknown: unknown);
}

String writeMarks(List<GridMark> marks) => [
  for (final mark in marks)
    '${mark.color}${mark.column}.${mark.row}${mark.endsLine ? '/' : ''}',
].join(' ');

/// Die Markierungen, nachdem [cells] in [color] angetippt sind; `null` ist der
/// Radierer.
///
/// Mit [lines] verbindet jedes Tippen mit dem Punkt davor; noch einmal auf
/// denselben Punkt beendet die Linie. Sonst hat jede Stelle nur eine Farbe, und
/// noch einmal dieselbe löscht sie.
List<GridMark> tapped(
  List<GridMark> marks,
  List<({int column, int row})> cells,
  String? color, {
  required bool lines,
}) {
  final result = [...marks];
  bool at(GridMark mark, ({int column, int row}) cell) =>
      mark.column == cell.column && mark.row == cell.row;

  if (lines && color != null) {
    if (cells.length == 1 &&
        result.isNotEmpty &&
        at(result.last, cells.single) &&
        result.last.color == color) {
      final last = result.removeLast();
      return result..add(_ended(last, !last.endsLine));
    }
    return result..addAll([
      for (final (:column, :row) in cells)
        (color: color, column: column, row: row, endsLine: false),
    ]);
  }
  final all =
      color != null &&
      cells.every(
        (cell) => marks.any((mark) => at(mark, cell) && mark.color == color),
      );
  for (final cell in cells) {
    if (lines) {
      final index = result.lastIndexWhere((mark) => at(mark, cell));
      if (index < 0) continue;
      final removed = result.removeAt(index);
      if (removed.endsLine && index > 0) {
        result[index - 1] = _ended(result[index - 1], true);
      }
    } else {
      result.removeWhere((mark) => at(mark, cell));
      if (color != null && !all) {
        result.add((
          color: color,
          column: cell.column,
          row: cell.row,
          endsLine: false,
        ));
      }
    }
  }
  return result;
}

GridMark _ended(GridMark mark, bool endsLine) =>
    (color: mark.color, column: mark.column, row: mark.row, endsLine: endsLine);
