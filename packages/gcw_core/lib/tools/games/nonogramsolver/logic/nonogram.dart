/// Nonogramm: Hinweise lesen, prüfen, lösen und aus einem Bild bilden.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../../../src/result.dart';
import '../../_common/cell_grid.dart';

/// Längen der gefüllten Stücke je Zeile und je Spalte.
typedef Hints = ({List<List<int>> rows, List<List<int>> columns});

/// Größte Zahl von Zeilen und Spalten.
const maxNonogramSize = 100;

/// Eine Zeile Text je Zeile oder Spalte; auch `;` trennt. Leer oder `0` heißt:
/// nichts gefüllt. Steht in [rows] JSON wie von nonograms.org, gilt nur das.
Result<Hints> readHints(String rows, String columns) {
  Err<Hints> error(String code, String field, [Object? at]) =>
      Err(AppException(code, fields: {'field': field, 'at': ?at}));

  final Hints hints;
  if (rows.trimLeft().startsWith('{')) {
    final read = _readJson(rows);
    if (read == null) return error('error_nonogramsolver_json', 'rows');
    hints = read;
  } else {
    final lists = <List<List<int>>>[];
    for (final (field, text) in [('rows', rows), ('columns', columns)]) {
      final list = <List<int>>[];
      for (final (i, line) in _lines(text).indexed) {
        final words = line
            .split(RegExp(r'[\s,.+]+'))
            .where((w) => w.isNotEmpty);
        final numbers = [for (final word in words) int.tryParse(word)];
        if (numbers.any((number) => number == null || number < 0)) {
          return error('error_nonogramsolver_$field', field, i + 1);
        }
        list.add([
          for (final number in numbers.nonNulls)
            if (number > 0) number,
        ]);
      }
      lists.add(list);
    }
    hints = (rows: lists.first, columns: lists.last);
  }

  final sizes = [
    ('rows', hints.rows, hints.columns.length),
    ('columns', hints.columns, hints.rows.length),
  ];
  for (final (field, list, _) in sizes) {
    if (list.isEmpty) return error('error_nonogramsolver_empty', field);
    if (list.length > maxNonogramSize) {
      return error('error_nonogramsolver_size', field);
    }
  }
  for (final (field, list, length) in sizes) {
    for (final (i, line) in list.indexed) {
      if (_sum(line) + line.length - 1 > length) {
        return error('error_nonogramsolver_$field', field, i + 1);
      }
    }
  }
  final [inRows, inColumns] = [
    for (final (_, list, _) in sizes)
      list.fold(0, (sum, line) => sum + _sum(line)),
  ];
  return inRows == inColumns
      ? Ok(hints)
      : Err(
          AppException(
            'error_nonogramsolver_sum',
            fields: {'field': 'columns', 'rows': inRows, 'columns': inColumns},
          ),
        );
}

int _sum(List<int> line) => line.fold(0, (a, b) => a + b);

List<String> _lines(String text) =>
    // Der letzte Zeilenumbruch beginnt keine neue Zeile.
    text.isEmpty
    ? const []
    : text.replaceFirst(RegExp(r'\r?\n[ \t]*$'), '').split(RegExp(r'\r?\n|;'));

Hints? _readJson(String text) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    return null;
  }
  List<List<int>>? read(Object? lines) {
    if (lines is! List<Object?>) return null;
    final result = <List<int>>[];
    for (final line in lines) {
      if (line is! List<Object?> || line.any((n) => n is! int || n < 0)) {
        return null;
      }
      result.add([
        for (final number in line.cast<int>())
          if (number > 0) number,
      ]);
    }
    return result;
  }

  if (json is! Map<String, Object?>) return null;
  final rows = read(json['rows']), columns = read(json['columns']);
  return rows == null || columns == null
      ? null
      : (rows: rows, columns: columns);
}

/// Die Hinweise zu einem Bild.
Hints hintsOf(CellGrid grid) {
  List<int> runs(Iterable<bool> line) {
    final result = <int>[];
    var length = 0;
    for (final filled in line.followedBy(const [false])) {
      if (filled) {
        length++;
      } else if (length > 0) {
        result.add(length);
        length = 0;
      }
    }
    return result;
  }

  return (
    rows: [
      for (var y = 0; y < grid.height; y++)
        runs([for (var x = 0; x < grid.width; x++) grid.at(x, y)]),
    ],
    columns: [
      for (var x = 0; x < grid.width; x++)
        runs([for (var y = 0; y < grid.height; y++) grid.at(x, y)]),
    ],
  );
}

String writeHints(List<List<int>> lines) =>
    [for (final line in lines) line.isEmpty ? '0' : line.join(' ')].join('\n');

/// Mögliche Zustände eines Kästchens.
const _empty = 1, _full = 2, _unknown = 3;

/// Alle Lösungen. Jeder Schritt liefert eine Lösung oder `null`, damit der Lauf
/// zwischendurch anhalten kann.
Iterable<CellGrid?> solveNonogram(Hints hints) sync* {
  final solver = _Solver(hints);
  final start = Uint8List(solver.width * solver.height)
    ..fillRange(0, solver.width * solver.height, _unknown);
  if (!solver.narrow(start)) return;
  final open = [start];
  while (open.isNotEmpty) {
    final cells = open.removeLast();
    final guess = solver.bestGuess(cells);
    if (guess < 0) {
      yield CellGrid(
        solver.width,
        solver.height,
        Uint8List.fromList([for (final cell in cells) cell == _full ? 1 : 0]),
      );
      continue;
    }
    for (final value in const [_empty, _full]) {
      final next = Uint8List.fromList(cells);
      next[guess] = value;
      if (solver.narrow(next, changed: guess)) open.add(next);
      yield null;
    }
  }
}

final class _Solver {
  _Solver(this.hints)
    : width = hints.columns.length,
      height = hints.rows.length;

  final Hints hints;
  final int width, height;

  /// Schließt aus Zeilen und Spalten, was sich schließen lässt. `false` bei einem
  /// Widerspruch. [changed] ist das einzige neue Kästchen, sonst gilt alles.
  bool narrow(Uint8List cells, {int? changed}) {
    // Zeilen haben die Nummern ab 0, Spalten die ab [height].
    final waiting = <int>{
      if (changed == null)
        for (var i = 0; i < height + width; i++) i
      else ...[changed ~/ width, height + changed % width],
    };
    while (waiting.isNotEmpty) {
      final line = waiting.first;
      waiting.remove(line);
      final row = line < height;
      final length = row ? width : height;
      final first = row ? line * width : line - height, step = row ? 1 : width;
      final before = Uint8List(length);
      for (var i = 0; i < length; i++) {
        before[i] = cells[first + i * step];
      }
      final after = _narrowLine(
        before,
        row ? hints.rows[line] : hints.columns[line - height],
      );
      if (after == null) return false;
      for (var i = 0; i < length; i++) {
        if (after[i] == before[i]) continue;
        cells[first + i * step] = after[i];
        waiting.add(row ? height + i : i);
      }
    }
    return true;
  }

  /// Ein offenes Kästchen neben möglichst viel Bekanntem oder -1.
  int bestGuess(Uint8List cells) {
    var best = -1, most = -1;
    final openInRow = Uint16List(height), openInColumn = Uint16List(width);
    for (final (i, cell) in cells.indexed) {
      if (cell != _unknown) continue;
      openInRow[i ~/ width]++;
      openInColumn[i % width]++;
    }
    for (final (i, cell) in cells.indexed) {
      if (cell != _unknown) continue;
      final known =
          width + height - openInRow[i ~/ width] - openInColumn[i % width];
      if (known > most) (best, most) = (i, known);
    }
    return best;
  }
}

/// Welche Zustände je Kästchen in irgendeiner Verteilung der Stücke vorkommen;
/// `null`, wenn es keine gibt.
Uint8List? _narrowLine(Uint8List line, List<int> runs) {
  final length = line.length, count = runs.length;
  // Länge des Stücks aus Kästchen, die gefüllt sein können, bis zu jeder Stelle.
  final fillable = Uint16List(length + 1);
  for (var i = 0; i < length; i++) {
    fillable[i + 1] = line[i] & _full == 0 ? 0 : fillable[i] + 1;
  }
  // starts[r][i]: Die ersten r Stücke passen in die ersten i Kästchen.
  // Nach einem Stück gehört das leere Kästchen dahinter dazu.
  final starts = [for (var r = 0; r <= count; r++) Uint8List(length + 2)];
  starts[0][0] = 1;
  for (var i = 0; i < length; i++) {
    if (line[i] & _empty != 0) starts[0][i + 1] = starts[0][i];
  }
  bool fits(int r, int end) {
    // Stück r endet vor Kästchen [end]; davor muss eines leer sein.
    final start = end - runs[r - 1];
    if (start < 0 || fillable[end] < runs[r - 1]) return false;
    if (r == 1) return starts[0][start] == 1;
    return start > 0 &&
        line[start - 1] & _empty != 0 &&
        starts[r - 1][start - 1] == 1;
  }

  for (var r = 1; r <= count; r++) {
    for (var i = 1; i <= length; i++) {
      if (line[i - 1] & _empty != 0 && starts[r][i - 1] == 1 || fits(r, i)) {
        starts[r][i] = 1;
      }
    }
  }
  if (starts[count][length] == 0) return null;

  // Rückwärts über alle Verteilungen, die bis zum Ende aufgehen.
  final result = Uint8List(length);
  final seen = [for (var r = 0; r <= count; r++) Uint8List(length + 1)];
  final open = [(count, length)];
  seen[count][length] = 1;
  void visit(int r, int i) {
    if (seen[r][i] == 1) return;
    seen[r][i] = 1;
    open.add((r, i));
  }

  while (open.isNotEmpty) {
    final (r, i) = open.removeLast();
    if (i == 0) continue;
    if (line[i - 1] & _empty != 0 && starts[r][i - 1] == 1) {
      result[i - 1] |= _empty;
      visit(r, i - 1);
    }
    if (r > 0 && fits(r, i)) {
      final start = i - runs[r - 1];
      for (var k = start; k < i; k++) {
        result[k] |= _full;
      }
      if (r > 1) {
        result[start - 1] |= _empty;
        visit(r - 1, start - 1);
      } else {
        visit(0, start);
      }
    }
  }
  return result;
}
