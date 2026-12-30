/// Aufbau eines Gitters: Größe, Köpfe und Beschriftung der Kästchen.
library;

import 'dart:math';

/// Größe, bis zu der sich ein Kästchen noch antippen lässt.
const maxGridSize = 60;

final class GridLayout {
  /// Kästchen, sonst Schnittpunkte von Linien.
  final bool boxes;
  final int columns, rows;
  final List<String> columnLabels, rowLabels;

  /// Zeile für Zeile; `null` ist ohne Beschriftung.
  final List<String?> boxLabels;

  GridLayout({
    required this.boxes,
    required this.columns,
    required this.rows,
    String boxLabels = '',
    String columnLabels = '',
    String rowLabels = '',
    String corner = 'top_left',
    bool vertical = false,
    String path = 'aligned',
  }) : columnLabels = readLabels(columnLabels, columns),
       rowLabels = readLabels(rowLabels, rows),
       boxLabels = List.filled(columns * rows, null) {
    if (!boxes) return;
    final cells = labelPath(
      columns,
      rows,
      corner: corner,
      vertical: vertical,
      path: path,
    );
    for (final (i, label) in readLabels(boxLabels, cells.length).indexed) {
      this.boxLabels[cells[i]] = label;
    }
  }

  /// Eine der Vorlagen; `null` bei `custom`.
  static GridLayout? preset(String id) {
    if (RegExp(r'^(boxes|intersections)_(\d+)x').firstMatch(id)
        case final match?) {
      final size = int.parse(match[2]!), boxes = match[1] == 'boxes';
      return GridLayout(
        boxes: boxes,
        columns: size,
        rows: size,
        boxLabels: '1-${size * size}',
        columnLabels: boxes ? '' : '1-$size',
        rowLabels: boxes ? '' : '1-$size',
      );
    }
    return switch (id) {
      // Wie auf dem Brett steht die Reihe 1 unten.
      'chessboard' => GridLayout(
        boxes: true,
        columns: 8,
        rows: 8,
        columnLabels: 'ABCDEFGH',
        rowLabels: '8-1',
      ),
      'germanlotto' => GridLayout(
        boxes: true,
        columns: 7,
        rows: 7,
        boxLabels: '1-49',
      ),
      'germantoto6from45' => GridLayout(
        boxes: true,
        columns: 7,
        rows: 7,
        boxLabels: '1-45',
      ),
      'eurojackpot5from50' => GridLayout(
        boxes: true,
        columns: 10,
        rows: 5,
        boxLabels: '1-50',
      ),
      _ => null,
    };
  }
}

final _part = RegExp(r'^(\d{1,9})(?:\s*-\s*(\d{1,9})(?:\s*#\s*(\d{1,9}))?)?$');

/// Liest höchstens [most] Beschriftungen: Bereiche wie `1-10, 20-30#2`, sonst
/// Wörter mit Leerzeichen oder Komma dazwischen, sonst einzelne Zeichen.
List<String> readLabels(String text, int most) {
  text = text.trim();
  if (text.isEmpty) return const [];
  if (text.contains(RegExp('[,-]'))) {
    final parts = [
      for (final part in text.split(',')) _part.firstMatch(part.trim()),
    ];
    if (!parts.contains(null)) {
      return [for (final part in parts) ..._range(part!, most)]
          .take(most)
          .toList();
    }
  }
  final words = text.contains(RegExp(r'[\s,]'))
      ? text.split(RegExp(r'[\s,]+')).where((word) => word.isNotEmpty)
      : text.runes.map(String.fromCharCode);
  return words.take(most).toList();
}

Iterable<String> _range(RegExpMatch match, int most) {
  final start = int.parse(match[1]!), end = int.parse(match[2] ?? match[1]!);
  final step = max(1, int.parse(match[3] ?? '1'));
  final count = min(most, (end - start).abs() ~/ step + 1);
  return [
    for (var i = 0; i < count; i++)
      '${start < end ? start + i * step : start - i * step}',
  ];
}

/// Alle Kästchen in der Reihenfolge ihrer Beschriftung, ab der Ecke [corner].
/// [vertical] läuft zuerst an der Spalte entlang.
List<int> labelPath(
  int columns,
  int rows, {
  required String corner,
  required bool vertical,
  required String path,
}) {
  // Gerechnet wird ab oben links nach rechts, danach gespiegelt.
  final length = vertical ? rows : columns, count = vertical ? columns : rows;
  int cell(int along, int across) {
    var (x, y) = vertical ? (across, along) : (along, across);
    if (corner.endsWith('right')) x = columns - 1 - x;
    if (corner.startsWith('bottom')) y = rows - 1 - y;
    return y * columns + x;
  }

  if (path != 'spiral') {
    return [
      for (var across = 0; across < count; across++)
        for (var i = 0; i < length; i++)
          cell(
            path == 'alternated' && across.isOdd ? length - 1 - i : i,
            across,
          ),
    ];
  }
  final result = <int>[];
  var (left, right, top, bottom) = (0, length - 1, 0, count - 1);
  while (left <= right && top <= bottom) {
    for (var i = left; i <= right; i++) {
      result.add(cell(i, top));
    }
    top++;
    for (var i = top; i <= bottom; i++) {
      result.add(cell(right, i));
    }
    right--;
    if (top <= bottom) {
      for (var i = right; i >= left; i--) {
        result.add(cell(i, bottom));
      }
      bottom--;
    }
    if (left <= right) {
      for (var i = bottom; i >= top; i--) {
        result.add(cell(left, i));
      }
      left++;
    }
  }
  return result;
}
