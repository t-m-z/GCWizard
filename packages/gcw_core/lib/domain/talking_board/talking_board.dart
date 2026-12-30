/// Sprechtafel der Bundeswehr: Tabelle „Numeral Code“, Authentisierungstabelle
/// und die Datei mit beiden (ARC-027).
library;

import 'dart:convert';

import '../optical_telegraphs/scene_parts.dart';
import '../randomizer/seeded_random.dart';
import '../../src/files.dart';
import '../../src/output.dart';
import '../../src/painter_scene.dart';
import '../../src/result.dart';

/// Der feste Inhalt der Tafel; nur die Buchstaben am Rand wechseln.
const _content = [
  '0123456789ABC',
  'D0123456789EF',
  'GH0123456789I',
  'JKL0123456789',
  '9MNO012345678',
  '89PQR01234567',
  '789STU0123456',
  '6789VWX012345',
  '56789YZA01234',
  '456789DEG0123',
  '3456789HIL012',
  '23456789NOR01',
  '123456789STU0',
];

/// Zeilen und Spalten der Authentisierungstabelle.
const authRows = 'ADEGHILNORSTU', authColumns = 'VWXYZ';

/// So viele Zahlen stehen in der Authentisierungstabelle.
const authCount = authRows.length * authColumns.length;

final class TalkingBoard {
  /// Buchstaben über den Spalten und vor den Zeilen, zusammen das Alphabet.
  final String columns, rows;
  const TalkingBoard(this.columns, this.rows);

  /// Zufällige Buchstaben am Rand.
  factory TalkingBoard.random(SeededRandom random) {
    final letters = random.shuffle(_alphabet.split('')).join();
    return TalkingBoard(letters.substring(0, 13), letters.substring(13));
  }

  /// Das Zeichen zu zwei Buchstaben, egal in welcher Reihenfolge. `null`, wenn
  /// beide am selben Rand stehen: So ein Paar bedeutet nichts und dient nur zur
  /// Tarnung.
  String? signOf(String pair) {
    var column = columns.indexOf(pair[0]), row = rows.indexOf(pair[1]);
    if (column < 0 && row < 0) {
      column = columns.indexOf(pair[1]);
      row = rows.indexOf(pair[0]);
    }
    return column < 0 || row < 0 ? null : _content[row][column];
  }

  /// Alle Paare für ein Zeichen, je Feld in beiden Reihenfolgen.
  List<String> pairsOf(String sign) => [
    for (final (y, line) in _content.indexed)
      for (var x = 0; x < 13; x++)
        if (line[x] == sign) ...[
          '${columns[x]}${rows[y]}',
          '${rows[y]}${columns[x]}',
        ],
  ];

  /// Ein Paar ohne Bedeutung.
  String fillerPair(SeededRandom random) {
    final edge = random.nextInt(2) == 0 ? columns : rows;
    return edge[random.nextInt(13)] + edge[random.nextInt(13)];
  }

  PainterScene get scene => _tableScene(columns.split(''), rows.split(''), [
    for (final line in _content) line.split(''),
  ]);
}

const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Zufällige Zahlen für die Authentisierungstabelle, jede höchstens einmal.
List<String> randomAuthCodes(SeededRandom random) => [
  for (final number in random.draw(authCount, 100, repeat: false))
    '$number'.padLeft(2, '0'),
];

PainterScene authScene(List<String> codes) =>
    _tableScene(authColumns.split(''), authRows.split(''), [
      for (var y = 0; y < authRows.length; y++)
        codes.sublist(y * authColumns.length, (y + 1) * authColumns.length),
    ]);

/// Hell wie auf Papier, in jedem Theme.
const _paper = 0xFFFFFFFF, _edge = 0xFFCFD8DC, _ink = 0xFF101820;

PainterScene _tableScene(
  List<String> columns,
  List<String> rows,
  List<List<String>> cells,
) {
  final width = columns.length + 1.0, height = rows.length + 1.0;
  PainterText text(int x, int y, String text) =>
      PainterText(x + 0.5, y + 0.5, text, size: 0.62, color: _ink);
  return PainterScene(width, height, [
    PainterPolygon(rectOutline(0, 0, width, height), color: _paper),
    PainterPolygon(rectOutline(0, 0, width, 1), color: _edge),
    PainterPolygon(rectOutline(0, 0, 1, height), color: _edge),
    for (final (x, letter) in columns.indexed) text(x + 1, 0, letter),
    for (final (y, letter) in rows.indexed) ...[
      text(0, y + 1, letter),
      for (final (x, cell) in cells[y].indexed) text(x + 1, y + 1, cell),
    ],
  ]);
}

AppException _error(
  String code,
  String field, [
  Map<String, Object> more = const {},
]) => AppException(code, fields: {'field': field, ...more});

/// Liest die Buchstaben am Rand; `null`, wenn beide Felder leer sind.
Result<TalkingBoard?> readBoard(String columns, String rows) {
  String letters(String text) => text.toUpperCase().replaceAll(_spaces, '');
  final top = letters(columns), side = letters(rows);
  if (top.isEmpty && side.isEmpty) return const Ok(null);
  for (final (field, text) in [('columns', top), ('rows', side)]) {
    if (text.length != 13 ||
        text.split('').any((c) => !_alphabet.contains(c))) {
      return Err(
        _error('error_talking_board_edge', field, {'count': text.length}),
      );
    }
  }
  final used = <String>{};
  for (final letter in '$top$side'.split('')) {
    if (!used.add(letter)) {
      return Err(
        _error('error_talking_board_twice', 'rows', {'letter': letter}),
      );
    }
  }
  return Ok(TalkingBoard(top, side));
}

/// Liest die 65 Zahlen der Authentisierungstabelle, Zeile für Zeile; `null`,
/// wenn das Feld leer ist.
Result<List<String>?> readAuthCodes(String text, [String field = 'table']) {
  final codes = [
    for (final code in text.trim().split(RegExp(r'[\s,;]+')))
      if (code.isNotEmpty) code.padLeft(2, '0'),
  ];
  if (codes.isEmpty) return const Ok(null);
  if (codes.length != authCount ||
      codes.any((code) => !RegExp(r'^\d\d$').hasMatch(code))) {
    return Err(
      _error('error_talking_board_table', field, {'count': codes.length}),
    );
  }
  return Ok(codes);
}

/// Was in einer gespeicherten Tafel steht; die Zahlen können fehlen.
typedef SavedBoard = ({TalkingBoard board, List<String>? codes});

/// Liest eine Datei, auch eine der alten App.
Result<SavedBoard> readBoardFile(FileValue file) {
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(file.bytes, allowMalformed: true));
  } on FormatException {
    return Err(_error('error_talking_board_file', 'file'));
  }
  if (json case {
    'xAxisNumeralCode': final String columns,
    'yAxisNumeralCode': final String rows,
  }) {
    final board = readBoard(columns, rows);
    if (board case Ok(value: final board?)) {
      // Das Tool zur Verschleierung hängt dort Platzhalter an, einen zu viel.
      final codes = switch (json['AuthentificationCode']) {
        final String text => readAuthCodes(text),
        _ => null,
      };
      return Ok((
        board: board,
        codes: codes is Ok<List<String>?> ? codes.value : null,
      ));
    }
  }
  return Err(_error('error_talking_board_file', 'file'));
}

typedef _Section = ({String labelKey, ToolOutput output});

/// Die Tafel als Bild, dazu die Datei zum Speichern. Mit [typed] stehen auch die
/// Eingaben da, um mit einer zufälligen oder geladenen Tafel weiterzuarbeiten.
List<_Section> boardSections(
  TalkingBoard board,
  List<String>? codes, {
  required bool typed,
}) => [
  (
    labelKey: 'talking_board.numeral',
    output: SceneOutput(
      [board.scene],
      name: 'numeral_code',
      display: '',
      large: true,
    ),
  ),
  if (codes != null)
    (
      labelKey: 'talking_board.auth',
      output: SceneOutput(
        [authScene(codes)],
        name: 'authentication_code',
        display: '',
        large: true,
      ),
    ),
  if (typed) ...[
    (labelKey: 'talking_board.columns', output: TextOutput(board.columns)),
    (labelKey: 'talking_board.rows', output: TextOutput(board.rows)),
    if (codes != null)
      (labelKey: 'talking_board.table', output: TextOutput(codes.join(' '))),
  ],
  (
    labelKey: 'talking_board.saved',
    output: BinaryOutput(
      utf8.encode(
        const JsonEncoder.withIndent('  ').convert({
          'xAxisNumeralCode': board.columns,
          'yAxisNumeralCode': board.rows,
          'AuthentificationCode': codes?.join(' ') ?? '',
        }),
      ),
      mime: 'application/json',
      name: 'talking_board.json',
    ),
  ),
];

final _spaces = RegExp(r'[\s.,;]+');

/// Buchstaben aus [text] als Paare; `null` bei anderen Zeichen oder wenn einer
/// übrig bleibt.
List<String>? readPairs(String text) {
  final letters = text.toUpperCase().replaceAll(_spaces, '');
  if (letters.length.isOdd || !RegExp(r'^[A-Z]*$').hasMatch(letters)) {
    return null;
  }
  return [
    for (var i = 0; i < letters.length; i += 2) letters.substring(i, i + 2),
  ];
}
