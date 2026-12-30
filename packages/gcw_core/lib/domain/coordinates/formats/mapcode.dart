/// MapCode: kurze Codes, die nur zusammen mit dem Kürzel des Gebiets gelten, und
/// lange, die überall gelten.
///
/// Nach https://github.com/mapcode-foundation/mapcode-js, übernommen aus der
/// alten App, ohne die fremden Schriften.
library;

/*
 * Copyright (C) 2003-2018 Stichting Mapcode Foundation (http://www.mapcode.com)
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../../src/coords_types.dart';
import 'mapcode_data.dart';
import 'values.dart';

const mapcodeSubtypes = [
  CoordinateSubtype('coords_mapcode_local', 'coord.mapcode.local'),
  CoordinateSubtype(
    'coords_mapcode_international',
    'coord.mapcode.international',
  ),
];

// Gebiete

final _territories = mapcodeTerritories.trim().split(RegExp(r'\s+'));
final _aliases = {
  for (final alias in mapcodeAliases.trim().split(RegExp(r'\s+')).reversed)
    alias.substring(0, 3): alias.substring(4),
};

const _parents2 = ['US', 'IN', 'CA', 'AU', 'MX', 'BR', 'RU', 'CN'];
const _parents3 = ['USA', 'IND', 'CAN', 'AUS', 'MEX', 'BRA', 'RUS', 'CHN'];

/// Die Welt als Ganzes.
const _earth = 532;
const _india = 407, _mexico = 411;

/// Länder mit Teilgebieten: erstes und letztes Teilgebiet und das Land.
const _parents = [
  (343, 393, 410), // USA
  (271, 306, _india),
  (394, 406, 495), // Kanada
  (307, 315, 408), // Australien
  (233, 264, _mexico),
  (316, 342, 409), // Brasilien
  (412, 494, 496), // Russland
  (497, 527, 528), // China
];

int? _parentOf(int territory) {
  for (final (first, last, parent) in _parents) {
    if (territory >= first && territory <= last) return parent;
  }
  return null;
}

/// Nummer eines Gebiets, wie das Original sie zählt; `AAA` ist die ganze Welt.
int mapcodeTerritoryNumber(String code) => _territories.indexOf(code);

int? _indexOf(String code) {
  final index = _territories.indexOf(code);
  return index < 0 ? null : index;
}

/// Ein Kürzel, dessen Land als Ziffer davorsteht, etwa `8BJ` für `CN-BJ`.
int? _numbered(String code) {
  final country = int.tryParse(code[0]);
  return country == null
      ? _indexOf(code)
      : _indexOf('${_parents2[country - 1]}-${code.substring(1)}');
}

/// Nummer zu `NLD`, `US-CA`, `USA-CA`, `CN-11` oder einem anderen Kürzel wie
/// `CA` für Kalifornien. Mehrdeutige zählen zuerst zu den USA, wie im Original.
int? _territory(String code) {
  final dash = code.lastIndexOf('-');
  if (dash >= 0) {
    final prefix = code.substring(0, dash), part = code.substring(dash + 1);
    var country = _parents2.indexOf(prefix);
    if (country < 0) country = _parents3.indexOf(prefix);
    if (country < 0) return null;
    final alias = _aliases[part.length == 3 ? part : '${country + 1}$part'];
    return _indexOf('${_parents2[country]}-$part') ??
        (alias == null ? null : _numbered(alias));
  }
  final local = code.length == 2 ? _aliases['1$code'] : null;
  if (local != null) return _numbered(local);
  if (_indexOf(code) ?? _indexOf('US-$code') case final index?) return index;
  final part = _territories.indexWhere((name) => name.endsWith('-$code'));
  if (part >= 0) return part;
  for (final MapEntry(:key, :value) in _aliases.entries) {
    if (key == code || (code.length == 2 && key.substring(1) == code)) {
      return _numbered(value);
    }
  }
  return null;
}

// Tabellen

/// Rechteck in Millionstel Grad.
final class _Box {
  final int west, south, east, north;
  const _Box(this.west, this.south, this.east, this.north);

  bool contains(int x, int y) =>
      south <= y && y < north && x >= west && x < east;
}

/// Ganze Umdrehung in Millionstel Grad.
const _turn = 360000000;

/// Alle Rechtecke. Jedes Gebiet hat mehrere, von kurzen Codes zu langen; das
/// letzte umschließt das ganze Gebiet.
final class _Table {
  final Int32List start, flags, west, south, width, height, divider;

  _Table._(List<Int32List> c)
    : start = c[0],
      flags = c[1],
      west = c[2],
      south = c[3],
      width = c[4],
      height = c[5],
      divider = c[6];

  factory _Table.unpack() {
    final bytes = const ZLibDecoder().decodeBytes(
      base64.decode(mapcodeTable.replaceAll('\n', '')),
    );
    var at = 0;
    int next() {
      var value = 0, shift = 1;
      while (true) {
        final byte = bytes[at++];
        value += (byte & 127) * shift;
        if (byte < 128) return value.isEven ? value ~/ 2 : -(value + 1) ~/ 2;
        shift *= 128;
      }
    }

    Int32List column(int length, {required bool steps}) {
      final values = Int32List(length);
      var last = 0;
      for (var i = 0; i < length; i++) {
        final value = next() + (steps ? last : 0);
        values[i] = last = value;
      }
      return values;
    }

    const boxes = 16357;
    return _Table._([
      column(534, steps: true),
      column(boxes, steps: false),
      column(boxes, steps: true),
      column(boxes, steps: true),
      column(boxes, steps: false),
      column(boxes, steps: false),
      column(boxes, steps: false),
    ]);
  }

  int first(int territory) => start[territory];
  int last(int territory) => start[territory + 1] - 1;

  static const _heights = [
    ...[0, 122309, 27539, 27449, 149759],
    ...[2681190, 60119, 62099, 491040, 86489],
  ];

  _Box box(int i) {
    final tall = height[i];
    return _Box(
      west[i],
      south[i],
      west[i] + width[i],
      south[i] + (tall < 10 ? _heights[tall] : tall),
    );
  }

  /// Zeichen vor und nach dem Punkt als zweistellige Zahl.
  int codex(int i) => 10 * ((flags[i] & 31) ~/ 5) + (flags[i] & 31) % 5 + 1;
  int length(int i) => (flags[i] & 31) ~/ 5 + (flags[i] & 31) % 5 + 1;

  /// 0 = Gitter, 1 = Gitter mit Buchstabe davor, 2 und 3 = fortlaufend.
  int type(int i) => (flags[i] >> 7) & 3;
  bool nameless(int i) => flags[i] & 64 != 0;
  bool restricted(int i) => flags[i] & 512 != 0;
  bool special(int i) => flags[i] & 1024 != 0;
  bool running(int i) => flags[i] & 256 != 0;
  String header(int i) => type(i) == 1 ? _digits[(flags[i] >> 11) & 31] : '';

  int firstNameless(int i, int from) {
    var first = i;
    while (first >= from && codex(first) == codex(i) && nameless(first)) {
      first--;
    }
    return first + 1;
  }

  int countNameless(int i, int from) {
    var end = i;
    while (codex(end) == codex(i)) {
      end++;
    }
    return end - firstNameless(i, from);
  }
}

final _table = _Table.unpack();

/// Wie viele Viertel-Millionstel Grad Länge so breit sind wie 90 Millionstel
/// Grad Breite, je 2^19 Millionstel Grad Breite vom Äquator an.
const _stretch = [
  ...[360, 360, 360, 360, 360, 360, 361, 361, 361, 361],
  ...[362, 362, 362, 363, 363, 363, 364, 364, 365, 366],
  ...[366, 367, 367, 368, 369, 370, 370, 371, 372, 373],
  ...[374, 375, 376, 377, 378, 379, 380, 382, 383, 384],
  ...[386, 387, 388, 390, 391, 393, 394, 396, 398, 399],
  ...[401, 403, 405, 407, 409, 411, 413, 415, 417, 420],
  ...[422, 424, 427, 429, 432, 435, 437, 440, 443, 446],
  ...[449, 452, 455, 459, 462, 465, 469, 473, 476, 480],
  ...[484, 488, 492, 496, 501, 505, 510, 515, 520, 525],
  ...[530, 535, 540, 546, 552, 558, 564, 570, 577, 583],
  ...[590, 598, 605, 612, 620, 628, 637, 645, 654, 664],
  ...[673, 683, 693, 704, 715, 726, 738, 751, 763, 777],
  ...[791, 805, 820, 836, 852, 869, 887, 906, 925, 946],
  ...[968, 990, 1014, 1039, 1066, 1094, 1123, 1154, 1187, 1223],
  ...[1260, 1300, 1343, 1389, 1438, 1490, 1547, 1609, 1676, 1749],
  ...[1828, 1916, 2012, 2118, 2237, 2370, 2521, 2691, 2887, 3114],
  ...[3380, 3696, 4077, 4547, 5139, 5910, 6952, 8443, 10747, 14784],
  ...[23681, 59485],
];

int _divider(_Box box) => box.south >= 0
    ? _stretch[box.south >> 19]
    : box.north >= 0
    ? _stretch[0]
    : _stretch[-box.north >> 19];

// Ziffern

const _digits = '0123456789BCDFGHJKLMNPQRSTVWXYZAEU';
const _powers = [1, 31, 961, 29791, 923521, 28629151, 887503681];
const _columns = [0, 5, 31, 168, 961, 5208, 29791, 165869, 923521];
const _rows = [0, 6, 31, 176, 961, 5456, 29791, 165869, 923521];

int _number(String text) =>
    text.split('').fold(0, (value, c) => value * 31 + _digits.indexOf(c));

String _text(int value, int length) {
  var out = '';
  for (var i = 0; i < length; i++) {
    out = _digits[value % 31] + out;
    value ~/= 31;
  }
  return out;
}

/// Drei Zeichen für eine Stelle in einem Feld aus 168 Spalten und 176 Zeilen.
String _triple(int x, int y) => y < 136
    ? _digits[x ~/ 28 + 6 * (y ~/ 34)] + _text(x % 28 * 34 + y % 34, 2)
    : _digits[x ~/ 24 + 24] + _text(x % 24 * 40 + y - 136, 2);

(int, int) _readTriple(String text) {
  final first = _digits.indexOf(text[0]), rest = _number(text.substring(1));
  return first < 24
      ? (first % 6 * 28 + rest ~/ 34, first ~/ 6 * 34 + rest % 34)
      : (rest ~/ 40 + 24 * (first - 24), rest % 40 + 136);
}

/// Felder in Streifen von sechs Spalten; der letzte Streifen ist breiter.
int _strips(int x, int y, int width, int height) {
  final last = (width - 4) ~/ 6, strip = min(x ~/ 6, last);
  final wide = strip == last ? width - last * 6 : 6;
  return height * 6 * strip + (height - 1 - y) * wide + x - strip * 6;
}

(int, int) _readStrips(int value, int width, int height) {
  final last = (width - 4) ~/ 6, strip = min(value ~/ (height * 6), last);
  final wide = strip == last ? width - last * 6 : 6;
  final rest = value - strip * height * 6;
  return (strip * 6 + rest % wide, height - 1 - rest ~/ wide);
}

int _up(int value, int divisor) => (value + divisor - 1) ~/ divisor;

/// Ein Code nur aus Ziffern bekommt Vokale, damit er nicht wie eine Zahl
/// aussieht.
String _withVowels(String code) {
  if (RegExp('[A-Z]').hasMatch(code) || code.indexOf('.') < 2) return code;
  final end = code.length - 2, value = int.parse(code.substring(end));
  return code.substring(0, end) +
      _digits[value ~/ 34 + 31] +
      _digits[value % 34];
}

/// Umkehrung, auch für die Schreibweisen mit A oder U vorn; `null`, wenn der Code
/// keiner sein kann.
String? _withoutVowels(String code) {
  final end = code.length - 2;
  var vowels = false;
  if (code[0] == 'A') {
    int digit(int at) => min(_digits.indexOf(code[at]), 31);
    final value = '${1000 + digit(end + 1) + 32 * digit(end)}';
    code = value[1] + code.substring(1, end) + value.substring(2);
    vowels = true;
  } else if (code[0] == 'U') {
    code = code.substring(1);
    vowels = true;
  } else if ('AEU'.contains(code[end])) {
    final value =
        'AEU'.indexOf(code[end]) * 34 + _digits.indexOf(code[end + 1]);
    if (value >= 100) return null;
    code = code.substring(0, end) + '$value'.padLeft(2, '0');
    vowels = true;
  }
  final dot = code.indexOf('.');
  if (dot < 2 || dot > 5 || RegExp('[AEU]').hasMatch(code)) return null;
  return vowels == RegExp('[A-Z]').hasMatch(code) ? null : code;
}

// Schreiben

String formatMapcode(Coordinate coordinate, CoordinateOptions options) {
  // Kleine Reste rechnet das Original in Bruchteilen eines Millionstel Grads.
  final lat = ((coordinate.latitude.clamp(-90, 90) + 90) * 810000000000 + 0.1)
      .floor();
  final turned =
      coordinate.longitude - 360 * (coordinate.longitude / 360).floor();
  final lon = (turned * 3240000000000 + 0.1).floor();
  var x = lon ~/ 3240000;
  if (x >= _turn ~/ 2) x -= _turn;
  final point = _Point(
    x,
    lat ~/ 810000 - 90000000,
    lon % 3240000 ~/ 810000,
    lat % 810000 > 0,
  );
  if (options.subtype == 'coords_mapcode_international') {
    return _write(point, _earth)!;
  }
  for (var territory = 0; territory < _earth; territory++) {
    final code = _write(point, territory);
    if (code != null) return '${_territories[territory]} $code';
  }
  return _write(point, _earth)!;
}

/// Ort in Millionstel Grad; [quarter] sind die Viertel dahinter, [above] sagt,
/// ob nach Norden noch etwas übrig ist.
final class _Point {
  final int x, y, quarter;
  final bool above;
  const _Point(this.x, this.y, this.quarter, this.above);

  /// Die Länge, wie sie zu [box] passt, auch jenseits der Datumsgrenze.
  _Point? within(_Box box) {
    for (final turned in [x, x + _turn, x - _turn]) {
      if (box.contains(turned, y)) return _Point(turned, y, quarter, above);
    }
    return null;
  }
}

/// Der kürzeste Code in [territory] oder `null`.
String? _write(_Point point, int territory) {
  final first = _table.first(territory), last = _table.last(territory);
  if (_table.flags[first] == 0) return null;
  if (territory != _earth && point.within(_table.box(last)) == null) {
    return null;
  }
  for (var i = first; i <= last; i++) {
    if (_table.codex(i) >= 54) continue;
    final box = _table.box(i), inside = point.within(box);
    if (inside == null) continue;
    String? code;
    if (_table.nameless(i)) {
      code = _writeNameless(inside, i, first, box);
    } else if (_table.type(i) > 1) {
      code = _writeRunning(inside, i);
    } else if (i == last && _parentOf(territory) != null) {
      // Lange Codes eines Teilgebiets sind die des Landes.
      return _write(point, _parentOf(territory)!);
    } else if (!_table.restricted(i)) {
      code = _table.header(i) + _writeGrid(inside, i, box);
    }
    if (code != null) return _withVowels(code);
  }
  return null;
}

/// Spalten und Zeilen des groben Gitters.
(int, int) _grid(int i, int prefix) {
  final divider = _table.divider[i];
  return divider == 1
      ? (_columns[prefix], _rows[prefix])
      : (_powers[prefix] ~/ divider, divider);
}

String _writeGrid(_Point point, int i, _Box box) {
  final original = _table.codex(i);
  final codex = switch (original) {
    21 => 22,
    14 => 23,
    _ => original,
  };
  final prefix = codex ~/ 10, postfix = codex % 10;
  final (columns, rows) = _grid(i, prefix);
  final width = _up(box.east - box.west, columns);
  final height = _up(box.north - box.south, rows);
  final column = (point.x - box.west) ~/ width;
  final row = (point.y - box.south) ~/ height;
  var head = _text(
    columns != rows && prefix > 2
        ? _strips(column, row, columns, rows)
        : column * rows + rows - 1 - row,
    prefix,
  );
  if (prefix == 4 && columns == 961 && rows == 961) head = _swap(head);

  final x = (point.x - box.west) % width ~/ _up(width, _columns[postfix]);
  final up = (point.y - box.south) % height ~/ _up(height, _rows[postfix]);
  final y = _rows[postfix] - 1 - up;
  var tail = postfix == 3
      ? _triple(x, y)
      : _text(x * _rows[postfix] + y, postfix);
  if (postfix == 4) tail = _swap(tail);
  return original == 14 ? '${head[0]}.${head[1]}$tail' : '$head.$tail';
}

/// Vertauscht das zweite und dritte von vier Zeichen.
String _swap(String text) => text[0] + text[2] + text[1] + text[3];

/// Wo im gemeinsamen Zahlenraum das Rechteck [index] von [count] beginnt.
int _offset(int index, int count, int codex) {
  if (codex != 21 && count <= 31) {
    final before = index * (31 ~/ count) + min(index, 31 % count);
    return before.toInt() * 961 * 961;
  }
  if (codex != 21 && count < 62) {
    final whole = 62 - count;
    if (index < whole) return index * 961 * 961;
    return (whole + (index - whole) ~/ 2) * 961 * 961 +
        ((index + count).isOdd ? 16 * 961 * 31 : 0);
  }
  return index * _share(count, codex);
}

int _share(int count, int codex) {
  final share = (codex == 21 ? 961 * 961 : 961 * 961 * 31) ~/ count;
  return count == 62 ? share + 1 : share ~/ 961 * 961;
}

String _writeNameless(_Point point, int i, int first, _Box box) {
  final codex = _table.codex(i), length = _table.length(i);
  final count = _table.countNameless(i, first);
  final divider = _divider(box), side = _table.divider[i];
  final x = (4 * (point.x - box.west) + point.quarter) ~/ divider;
  var y = (box.north - point.y) ~/ 90;
  if ((box.north - point.y) % 90 == 0 && point.above) y--;

  var value = _offset(i - _table.firstNameless(i, first), count, codex);
  if (_table.special(i)) {
    final rows = 1 + (box.north - box.south) ~/ 90;
    value += _strips(x, rows - 1 - y, side * side ~/ rows, rows);
  } else {
    value += x * side + y;
  }
  final text = _text(value, length + 1);
  if (length == 4 && codex == 22 && side == 961 && !_table.special(i)) {
    return '${text[0]}${text[1]}${text[3]}.${text[2]}${text[4]}';
  }
  final dot = length == 3 || codex == 13 ? 2 : 3;
  return length == 3 || length == 4
      ? '${text.substring(0, dot)}.${text.substring(dot)}'
      : text;
}

/// Die Rechtecke mit fortlaufender Nummer ab [i]: Felder zu 168 mal 176
/// Stellen, Beginn und Länge im gemeinsamen Zahlenraum.
Iterable<({int index, _Box box, int columns, int rows, int start, int size})>
_runs(int i) sync* {
  const field = 961 * 31;
  final codex = _table.codex(i);
  final round = codex >= 23 ? 961 * 961 * 31 : 961 * 961;
  var start = 0;
  for (; _table.codex(i) == codex && _table.type(i) > 1; i++) {
    final box = _table.box(i);
    final columns = _up(_up((box.east - box.west) * 4, _divider(box)), 168);
    final rows = _up(_up(box.north - box.south, 90), 176);
    var size = columns * rows * field;
    if (_table.type(i) == 2) size = _up(start + size, round) * round - start;
    yield (
      index: i,
      box: box,
      columns: columns,
      rows: rows,
      start: start,
      size: size,
    );
    start += size;
  }
}

String? _writeRunning(_Point point, int i) {
  final codex = _table.codex(i);
  var first = i;
  while (_table.running(first - 1) && _table.codex(first - 1) == codex) {
    first--;
  }
  for (final run in _runs(first)) {
    if (run.index != i) continue;
    final box = run.box;
    final width = _up(box.east - box.west, run.columns * 168);
    final height = _up(box.north - box.south, run.rows * 176);
    final x = (point.x - box.west) ~/ width;
    var y = (box.north - point.y) ~/ height;
    if ((box.north - point.y) % height == 0 && point.above) y--;
    final field = run.start ~/ (961 * 31) + x ~/ 168 * run.rows + y ~/ 176;
    return '${_text(field, _table.length(i) - 2)}.${_triple(x % 168, y % 176)}';
  }
  return null;
}

// Lesen

final _pattern = RegExp(
  r'^(?:([A-Z]{2,3}(?:-[A-Z\d]{2,3})?)\s+)?'
  r'([A-HJ-NP-Z\d]{2,6}\.[A-HJ-NP-Z\d]{2,4})(?:-([A-HJ-NP-Z\d]{1,8}))?$',
);

Coordinate? parseMapcode(
  String input,
  CoordinateOptions options, {
  required bool whole,
}) {
  final match = _pattern.firstMatch(input.trim().toUpperCase());
  if (match == null) return null;
  final name = match.group(1);
  var territory = name == null ? _earth : _territory(name);
  final code = _withoutVowels(match.group(2)!);
  if (territory == null || code == null) return null;
  // Lange Codes gelten für das ganze Land oder die ganze Welt.
  if (code.length >= 10) territory = _earth;
  final parent = _parentOf(territory);
  if (parent != null &&
      code.length >= (parent == _india || parent == _mexico ? 8 : 9)) {
    territory = parent;
  }
  return _read(code, _refine(match.group(3) ?? ''), territory);
}

/// Bereich in Bruchteilen, 3.240.000 je Millionstel Grad Länge und 810.000 je
/// Millionstel Grad Breite.
final class _Zone {
  final int west, south, east, north;
  const _Zone(this.west, this.south, this.east, this.north);

  bool get isEmpty => east <= west || north <= south;

  _Zone cut(_Box box) {
    var from = box.west * 3240000, to = box.east * 3240000;
    if (to < 0 && west > 0) {
      from += _turn * 3240000;
      to += _turn * 3240000;
    } else if (from > 3240000 && east < 0) {
      from -= _turn * 3240000;
      to -= _turn * 3240000;
    }
    return _Zone(
      max(west, from),
      max(south, box.south * 810000),
      min(east, to),
      min(north, box.north * 810000),
    );
  }

  (int, int) get middle =>
      (((west + east) / 2).floor(), ((south + north) / 2).floor());
}

/// Zusätzliche Stellen hinter dem Strich: Lage im Feld und Feingröße in
/// Teilen von 30^4.
typedef _Extra = ({int x, int y, int width, int height});

_Extra? _refine(String text) {
  var x = 0, y = 0, size = 810000;
  for (var i = 0; i < text.length; i += 2) {
    final first = _digits.indexOf(text[i]);
    final second = i + 1 < text.length ? _digits.indexOf(text[i + 1]) : 0;
    if (first >= 30 || second >= 30) return null;
    size ~/= 30;
    x += (first % 5 * 6 + second % 6) * size;
    y += (first ~/ 5 * 5 + second ~/ 6) * size;
  }
  final odd = text.length.isOdd;
  return (
    x: x,
    y: y,
    width: odd ? 6 * size : size,
    height: odd ? 5 * size : size,
  );
}

/// Feld ab der Ecke [x], [y] mit [width] Viertel-Millionstel Grad Länge und
/// [height] Millionstel Grad Breite; negativ geht es nach Süden. Nicht über
/// [east] und die Breite [end] hinaus.
_Zone _zone(
  _Extra extra,
  int x,
  int y,
  int width,
  int height, {
  int quarters = 0,
  required int east,
  required int end,
}) {
  final west = x * 3240000 + quarters * 810000 + extra.x * width;
  final edge = y * 810000 + extra.y * height, tall = extra.height * height;
  final down = height < 0;
  final south = down ? edge + 1 + tall : edge;
  final north = down ? edge + 1 : edge + tall;
  return _Zone(
    west,
    down ? max(south, end * 810000) : south,
    min(west + extra.width * width, east * 3240000),
    down ? north : min(north, end * 810000),
  );
}

Coordinate? _read(String code, _Extra? extra, int territory) {
  if (extra == null) return null;
  final first = _table.first(territory), last = _table.last(territory);
  if (_table.flags[first] == 0) return null;
  final prefix = code.indexOf('.'), postfix = code.length - 1 - prefix;
  final shape = prefix * 10 + postfix;
  final all = _table.box(last);

  _Zone? zone;
  for (var i = first; i <= last && zone == null; i++) {
    final codex = _table.codex(i), type = _table.type(i);
    if (_table.nameless(i)) {
      if ((codex, shape) case (21, 22) || (22, 32) || (13, 23)) {
        zone = _readNameless(code, extra, i, first);
        if (zone == null) return null;
      }
    } else if (type == 0 && (shape == codex || (shape == 22 && codex == 21))) {
      zone = _readGrid(code, extra, i)?.cut(all);
      if (zone == null) return null;
      if (!zone.isEmpty && _table.restricted(i)) {
        zone = _restrict(zone, first, i);
        if (zone == null) return null;
      }
    } else if (type == 1 &&
        codex + 10 == shape &&
        _table.header(i) == code[0]) {
      zone = _readGrid(code.substring(1), extra, i);
      if (zone == null) return null;
    } else if (type > 1 && postfix == 3 && _table.length(i) == prefix + 2) {
      zone = _readRunning(code, extra, i);
      if (zone == null) return null;
    }
  }
  zone = zone?.cut(all);
  if (zone == null || zone.isEmpty) return null;
  final (x, y) = zone.middle;
  return validCoordinate(
    min(y / 810000000000, 90),
    normalizeLongitude(x / 3240000000000),
  );
}

/// Manche Rechtecke gelten nur, wo auch ein kürzerer Code beginnt. Trifft der
/// Bereich genau eins davon am Rand, zählt nur der gemeinsame Teil.
_Zone? _restrict(_Zone zone, int first, int i) {
  final (x, y) = zone.middle;
  final point = _Point((x / 3240000).floor(), (y / 810000).floor(), 0, false);
  final parts = <_Zone>[];
  for (var j = first; j < i; j++) {
    if (_table.restricted(j)) continue;
    final box = _table.box(j);
    if (point.within(box) != null) return zone;
    final part = zone.cut(box);
    if (!part.isEmpty) parts.add(part);
  }
  return parts.isEmpty ? null : (parts.length == 1 ? parts[0] : zone);
}

_Zone? _readGrid(String code, _Extra extra, int i) {
  var prefix = code.indexOf('.'), postfix = code.length - 1 - prefix;
  var head = code.substring(0, prefix), tail = code.substring(prefix + 1);
  if (prefix == 1 && postfix == 4) {
    head += tail[0];
    tail = tail.substring(1);
    prefix = 2;
    postfix = 3;
  }
  final (columns, rows) = _grid(i, prefix);
  if (prefix == 4 && columns == 961 && rows == 961) head = _swap(head);
  final value = _number(head);
  final (column, row) = columns != rows && prefix > 2
      ? _readStrips(value, columns, rows)
      : (value ~/ rows, rows - 1 - value % rows);

  final box = _table.box(i);
  final width = _up(box.east - box.west, columns);
  final height = _up(box.north - box.south, rows);
  final west = box.west + column * width, south = box.south + row * height;
  if (postfix == 4) tail = _swap(tail);
  final (x, y) = postfix == 3
      ? _readTriple(tail)
      : (_number(tail) ~/ _rows[postfix], _number(tail) % _rows[postfix]);
  final fineWidth = _up(width, _columns[postfix]);
  final fineHeight = _up(height, _rows[postfix]);
  final cornerX = west + x * fineWidth;
  final cornerY = south + (_rows[postfix] - 1 - y) * fineHeight;
  if (_Point(cornerX, cornerY, 0, false).within(box) == null) return null;
  return _zone(
    extra,
    cornerX,
    cornerY,
    fineWidth * 4,
    fineHeight,
    east: min(west + width, box.east),
    end: min(south + height, box.north),
  );
}

_Zone? _readNameless(String code, _Extra extra, int i, int first) {
  final codex = _table.codex(i), count = _table.countNameless(i, first);
  final start = _table.firstNameless(i, first);
  var text = code.replaceFirst('.', '');
  final lead = _digits.indexOf(text[0]);
  // Das letzte Rechteck, das nicht hinter dem Code beginnt. Vertauschte
  // Zeichen ändern daran nichts: Sie stehen hinter dem Anfang.
  int index;
  var swapped = false;
  if (codex != 21 && count <= 31) {
    final size = 31 ~/ count, rest = 31 % count;
    if (lead < rest * (size + 1)) {
      index = lead ~/ (size + 1);
    } else {
      index = rest + (lead - rest * (size + 1)) ~/ size;
      swapped = size == 1 && codex == 22;
    }
  } else if (codex != 21 && count < 62) {
    final whole = 62 - count;
    index = lead < whole ? lead : 2 * lead - whole;
    swapped = lead < whole && codex == 22;
  } else {
    index = _number(text) ~/ _share(count, codex);
  }
  if (swapped && !_table.special(start + index)) {
    text = text.substring(0, 2) + text[3] + text[2] + text[4];
  }
  var value = _number(text);
  if (codex != 21 && count > 31 && count < 62 && index >= 62 - count) {
    if (value - _offset(index, count, codex) >= 16 * 961 * 31) index++;
  }
  if (index >= count) return null;
  value -= _offset(index, count, codex);

  final box = _table.box(start + index), side = _table.divider[start + index];
  var columns = side;
  int x, y;
  if (_table.special(start + index)) {
    final rows = 1 + (box.north - box.south) ~/ 90;
    columns = side * side ~/ rows;
    (x, y) = _readStrips(value, columns, rows);
    y = rows - 1 - y;
  } else {
    (x, y) = (value ~/ side, value % side);
  }
  if (x >= columns) return null;
  final divider = _divider(box);
  return _zone(
    extra,
    box.west + x * divider ~/ 4,
    box.north - y * 90,
    divider,
    -90,
    quarters: x * divider % 4,
    east: box.east,
    end: box.south,
  );
}

_Zone? _readRunning(String code, _Extra extra, int i) {
  final value = _number(code.substring(0, code.indexOf('.'))) * 961 * 31;
  final (x, y) = _readTriple(code.substring(code.length - 3));
  for (final run in _runs(i)) {
    if (value < run.start || value >= run.start + run.size) continue;
    final box = run.box;
    final width = _up(box.east - box.west, run.columns * 168);
    final height = _up(box.north - box.south, run.rows * 176);
    final field = (value - run.start) ~/ (961 * 31);
    final cornerX = box.west + (x + 168 * (field ~/ run.rows)) * width;
    final cornerY = box.north - (y + 176 * (field % run.rows)) * height;
    if (cornerY != box.north &&
        _Point(cornerX, cornerY, 0, false).within(box) == null) {
      return null;
    }
    return _zone(
      extra,
      cornerX,
      cornerY,
      width * 4,
      -height,
      east: box.east,
      end: box.south,
    );
  }
  return null;
}
