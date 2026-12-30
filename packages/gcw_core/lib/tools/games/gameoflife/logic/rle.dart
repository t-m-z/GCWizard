/// Muster als Text: RLE, die übliche Kurzschrift für das Spiel des Lebens, und
/// Zeilen aus `.` und `O` (Dateien mit der Endung `.cells`).
library;

import '../../_common/cell_grid.dart';
import 'rules.dart';

typedef LifePattern = ({CellGrid grid, LifeRules? rules});

/// Größte Breite und Höhe.
const maxLifeSize = 2000;

final _header = RegExp(
  r'^[ \t]*x\s*=\s*(\d+)\s*,\s*y\s*=\s*(\d+)(.*)$',
  multiLine: true,
  caseSensitive: false,
);
final _onlyRuns = RegExp(r'^[\dbo$\s]*[$!][\dbo$\s!]*$');
final _run = RegExp(r'(\d*)\s*([.A-Zabo$!])');

bool _isRle(String text) => _header.hasMatch(text) || _onlyRuns.hasMatch(text);

/// Liest ein Muster. `null`, wenn es größer ist als [maxLifeSize].
LifePattern? readPattern(String text) =>
    _isRle(text) ? _readRle(text) : _readLines(text);

LifePattern? _readLines(String text) {
  // In `.cells` beginnen Bemerkungen mit einem Ausrufezeichen.
  final grid = readCells(
    text
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('!'))
        .join('\n'),
  );
  final (width, height) = grid.extent;
  if (width > maxLifeSize || height > maxLifeSize) return null;
  return (grid: grid.resized(width, height), rules: null);
}

LifePattern? _readRle(String text) {
  final header = _header.firstMatch(text);
  final body = text
      .substring(header?.end ?? 0)
      .split('\n')
      .where((line) => !line.startsWith('#'))
      .join('\n');
  final runs = <(int x, int y, int length)>[];
  var x = 0, y = 0;
  var width = header == null ? 0 : int.tryParse(header[1]!) ?? maxLifeSize + 1;
  var height = header == null ? 0 : int.tryParse(header[2]!) ?? maxLifeSize + 1;
  for (final match in _run.allMatches(body)) {
    final sign = match[2]!;
    if (sign == '!') break;
    final count = match[1]!.isEmpty ? 1 : int.tryParse(match[1]!) ?? 0;
    if (count > maxLifeSize) return null;
    if (sign == r'$') {
      y += count;
      x = 0;
      continue;
    }
    if (sign != 'b' && sign != '.') {
      runs.add((x, y, count));
      if (x + count > width) width = x + count;
      if (y + 1 > height) height = y + 1;
    }
    x += count;
  }
  if (width > maxLifeSize || height > maxLifeSize) return null;
  final grid = CellGrid(width, height);
  for (final (x, y, length) in runs) {
    for (var i = 0; i < length; i++) {
      grid.set(x + i, y);
    }
  }
  return (grid: grid, rules: _readRules(header?[3] ?? ''));
}

/// `B3/S23`, `S23/B3` oder nur Ziffern in der Folge `23/3` (überleben, Geburt).
LifeRules? _readRules(String text) {
  final rule = RegExp(
    r'rule\s*=\s*(.*)',
    caseSensitive: false,
  ).firstMatch(text)?[1]?.toUpperCase();
  if (rule == null) return null;
  final birth = RegExp(r'B([0-8]*)').firstMatch(rule),
      survive = RegExp(r'S([0-8]*)').firstMatch(rule);
  if (birth != null && survive != null) {
    return LifeRules(survive[1]!, birth[1]!);
  }
  final digits = RegExp(r'^([0-8]*)/([0-8]*)').firstMatch(rule);
  return digits == null ? null : LifeRules(digits[1]!, digits[2]!);
}

/// Schreibt [grid] als RLE, höchstens 70 Zeichen je Zeile.
String writeRle(CellGrid grid, LifeRules rules) {
  final lines = ['x = ${grid.width}, y = ${grid.height}, rule = $rules'];
  var line = '', ends = 0;
  void add(int count, String sign) {
    final run = '${count > 1 ? count : ''}$sign';
    if (line.length + run.length > 70) {
      lines.add(line);
      line = '';
    }
    line += run;
  }

  for (var y = 0; y < grid.height; y++) {
    var x = 0;
    while (x < grid.width) {
      final alive = grid.at(x, y), start = x;
      while (x < grid.width && grid.at(x, y) == alive) {
        x++;
      }
      // Leeres am Ende einer Zeile fällt weg.
      if (!alive && x == grid.width) break;
      if (ends > 0) add(ends, r'$');
      ends = 0;
      add(x - start, alive ? 'o' : 'b');
    }
    ends++;
  }
  add(1, '!');
  lines.add(line);
  return lines.join('\n');
}
