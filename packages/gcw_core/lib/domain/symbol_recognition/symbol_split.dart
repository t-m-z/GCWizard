/// Ein Bild in einzelne Zeichen zerlegen und gleiche Zeichen finden.
///
/// Der Weg der alten App: Leere Zeilen und Spalten trennen, nahe Teile gehören
/// zusammen, und verglichen wird ein Raster aus 8 mal 8 Punkten.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../src/run_contract.dart';
import '../images/image_file.dart';

/// Helligkeit je Punkt, 0 ist schwarz. Durchsichtiges zählt als weiß.
final class Brightness {
  final int width, height;
  final Uint8List values;
  const Brightness(this.width, this.height, this.values);

  factory Brightness.of(Picture picture) {
    final (:width, :height, :data, channels: _) = imageSamples(
      picture,
      channels: 4,
    );
    final values = Uint8List(width * height);
    for (var i = 0, from = 0; i < values.length; i++, from += 4) {
      final luminance =
          0.299 * data[from] + 0.587 * data[from + 1] + 0.114 * data[from + 2];
      values[i] = (255 - (255 - luminance) * data[from + 3] / 255).round();
    }
    return Brightness(width, height, values);
  }
}

/// Lage eines Zeichens im Bild; [right] und [bottom] gehören nicht mehr dazu.
final class SymbolBox {
  final int left, top, right, bottom;
  const SymbolBox(this.left, this.top, this.right, this.bottom);

  int get width => right - left;
  int get height => bottom - top;

  SymbolBox join(SymbolBox other) => SymbolBox(
    min(left, other.left),
    min(top, other.top),
    max(right, other.right),
    max(bottom, other.bottom),
  );

  /// Freie Punkte dazwischen, waagerecht oder senkrecht, was weiter ist.
  int distance(SymbolBox other) => max(
    max(left, other.left) - min(right, other.right),
    max(top, other.top) - min(bottom, other.bottom),
  );
}

/// Mehr Teile sind kein Text, sondern Rauschen.
const maxSymbols = 3000;

/// Die Zeichen in [picture], Zeile für Zeile. Dunkel ist ein Punkt bis
/// [black]. Teile, die höchstens [gap] Prozent der größten Zeichenbreite
/// auseinanderliegen, gehören zusammen; bei 0 nur Teile derselben Zeile mit
/// kleinem Abstand. `null`: zu viele Teile.
Future<List<List<SymbolBox>>?> splitSymbols(
  Brightness picture, {
  required int black,
  required int gap,
  required RunContext ctx,
}) async {
  final parts = <SymbolBox>[];
  final rows = _runs(
    0,
    picture.height,
    (y) => _dark(picture, SymbolBox(0, y, picture.width, y + 1), black),
  );
  for (final (top, bottom) in rows) {
    // Eine einzelne Punktreihe ist ein Krümel, kein Zeichen.
    if (bottom - top < 2) continue;
    final columns = _runs(
      0,
      picture.width,
      (x) => _dark(picture, SymbolBox(x, top, x + 1, bottom), black),
    );
    for (final (left, right) in columns) {
      if (right - left < 2) continue;
      parts.add(
        trimSymbol(picture, SymbolBox(left, top, right, bottom), black),
      );
      if (parts.length > maxSymbols) return null;
    }
    await ctx.checkpoint();
  }
  if (parts.isEmpty) return const [];
  final widest = parts.map((part) => part.width).reduce(max);
  if (gap == 0) {
    // Wie in der alten App: ein Zehntel der Breite, aber nie über Zeilen
    // hinweg.
    var limit = widest / 10;
    for (var i = 1; i < rows.length; i++) {
      limit = min(limit, rows[i].$1 - rows[i - 1].$2 - 1);
    }
    await _join(parts, max(0, limit), ctx);
  } else {
    await _join(parts, widest * gap / 100, ctx);
  }
  return _lines(parts);
}

/// Der Teil von [box] ohne leeren Rand.
SymbolBox trimSymbol(Brightness picture, SymbolBox box, int black) {
  var SymbolBox(:left, :top, :right, :bottom) = box;
  while (top < bottom - 1 &&
      !_dark(picture, SymbolBox(left, top, right, top + 1), black)) {
    top++;
  }
  while (bottom > top + 1 &&
      !_dark(picture, SymbolBox(left, bottom - 1, right, bottom), black)) {
    bottom--;
  }
  while (left < right - 1 &&
      !_dark(picture, SymbolBox(left, top, left + 1, bottom), black)) {
    left++;
  }
  while (right > left + 1 &&
      !_dark(picture, SymbolBox(right - 1, top, right, bottom), black)) {
    right--;
  }
  return SymbolBox(left, top, right, bottom);
}

bool _dark(Brightness picture, SymbolBox box, int black) {
  for (var y = box.top; y < box.bottom; y++) {
    final row = y * picture.width;
    for (var x = box.left; x < box.right; x++) {
      if (picture.values[row + x] <= black) return true;
    }
  }
  return false;
}

/// Zusammenhängende Stellen von [from] bis [to], an denen [full] gilt.
List<(int, int)> _runs(int from, int to, bool Function(int) full) {
  final result = <(int, int)>[];
  int? start;
  for (var i = from; i < to; i++) {
    if (full(i)) {
      start ??= i;
    } else if (start != null) {
      result.add((start, i));
      start = null;
    }
  }
  if (start != null) result.add((start, to));
  return result;
}

/// Fasst Teile zusammen, bis alle weiter als [limit] Punkte auseinanderliegen.
Future<void> _join(List<SymbolBox> parts, num limit, RunContext ctx) async {
  for (var changed = true; changed;) {
    changed = false;
    for (var i = 0; i < parts.length; i++) {
      for (var j = parts.length - 1; j > i; j--) {
        if (parts[i].distance(parts[j]) <= limit) {
          parts[i] = parts[i].join(parts.removeAt(j));
          changed = true;
        }
      }
      if (i % 50 == 0) await ctx.checkpoint();
    }
  }
}

/// Ordnet [boxes] wie beim Lesen. In eine Zeile gehört, was sie wenigstens zur
/// Hälfte überdeckt.
List<List<SymbolBox>> _lines(List<SymbolBox> boxes) {
  final lines = <(SymbolBox, List<SymbolBox>)>[];
  for (final box in boxes..sort((a, b) => b.height.compareTo(a.height))) {
    final at = lines.indexWhere(
      (line) =>
          2 * (min(line.$1.bottom, box.bottom) - max(line.$1.top, box.top)) >=
          box.height,
    );
    if (at < 0) {
      lines.add((box, [box]));
    } else {
      lines[at].$2.add(box);
    }
  }
  lines.sort((a, b) => a.$1.top.compareTo(b.$1.top));
  return [
    for (final (_, line) in lines)
      line..sort((a, b) => a.left.compareTo(b.left)),
  ];
}
