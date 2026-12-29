/// Gespreiztes Schachbrett: Die Zeichen der Kopfzeile haben eine Ziffer. Unter
/// ihren Lücken beginnt je eine weitere Zeile, deren Zeichen zwei Ziffern haben.
/// Der Punkt steht für das Leerzeichen.
library;

import '../../../src/result.dart';

const _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _digits = '0123456789';

final class Checkerboard {
  const Checkerboard._(this._cells, this._columns, this._gaps, this._digitRow);

  /// Ziffern → Zeichen; an den Lücken der Kopfzeile ein Leerzeichen.
  final Map<String, String> _cells;
  final String _columns;

  /// Spalten der Lücken, zugleich Beschriftung der weiteren Zeilen.
  final List<String> _gaps;
  final bool _digitRow;

  /// Nach [key] und [alphabet] füllen die fehlenden Zeichen das Feld auf. Ohne
  /// [digitRow] kommt vor jede Ziffer ein Schrägstrich.
  static Result<Checkerboard> create({
    required String key,
    required String alphabet,
    required String columns,
    required bool digitRow,
    required bool reverse,
  }) {
    key = key.toUpperCase().padRight(10);
    final head = key.replaceAll(' ', '');
    if (key.length != 10 ||
        head.length != (digitRow ? 7 : 8) ||
        head.split('').toSet().length != head.length ||
        head.contains(RegExp('[^A-Z./]'))) {
      return const Err(
        AppException('error_straddling_key', fields: {'field': 'key'}),
      );
    }
    if (columns.isEmpty) columns = _digits;
    if (columns.length != 10 || !_digits.split('').every(columns.contains)) {
      return const Err(
        AppException('error_straddling_columns', fields: {'field': 'columns'}),
      );
    }
    String ordered(String text) =>
        reverse ? text.split('').reversed.join() : text;
    final all =
        alphabet.toUpperCase().replaceAll(
          RegExp(digitRow ? '[^A-Z0-9./]' : '[^A-Z./]'),
          '',
        ) +
        ordered(_letters) +
        (digitRow ? '${ordered(_digits)}.' : './');
    final rest = {
      for (final char in all.split(''))
        if (!head.contains(char)) char,
    };
    final gaps = [
      for (var i = 0; i < 10; i++)
        if (key[i] == ' ') columns[i],
    ];
    return Ok(
      Checkerboard._(
        {
          for (var i = 0; i < 10; i++) columns[i]: key[i],
          for (final (i, char) in rest.take(10 * gaps.length).indexed)
            gaps[i ~/ 10] + columns[i % 10]: char,
        },
        columns,
        gaps,
        digitRow,
      ),
    );
  }

  /// Zeichen außer Buchstaben, Ziffern, Punkt, Schrägstrich und Leerzeichen
  /// entfallen.
  Result<String> encode(String text) {
    final codes = {
      for (final MapEntry(:key, :value) in _cells.entries) value: key,
    };
    final buffer = StringBuffer();
    final known = RegExp('[A-Z0-9./ ]');
    for (final match in known.allMatches(text.toUpperCase())) {
      final char = match[0]! == ' ' ? '.' : match[0]!;
      final code = switch (char) {
        // Ein Schrägstrich würde die Ziffer danach ankündigen.
        '/' when !_digitRow => null,
        _ when !_digitRow && _digits.contains(char) => '${codes['/']}$char',
        _ => codes[char],
      };
      if (code == null) {
        return Err(
          AppException(
            'error_straddling_character',
            fields: {'field': 'input', 'character': match[0]},
          ),
        );
      }
      buffer.write(code);
    }
    return Ok('$buffer');
  }

  /// Andere Zeichen als Ziffern entfallen, ebenso ein unvollständiges Ende.
  String decode(String text) {
    final digits = RegExp('[0-9]').allMatches(text).map((m) => m[0]!).iterator;
    final buffer = StringBuffer();
    while (digits.moveNext()) {
      var char = _cells[digits.current];
      if (char == ' ') {
        final row = digits.current;
        if (!digits.moveNext()) break;
        char = _cells[row + digits.current];
      }
      if (char == '/' && !_digitRow) {
        if (!digits.moveNext()) break;
        char = digits.current;
      }
      buffer.write(char == '.' ? ' ' : char ?? '');
    }
    return '$buffer';
  }

  /// Für Festbreite, ohne Lücken zwischen den Spalten: sonst zu breit für ein
  /// Handy.
  String get grid => [
    '  | $_columns',
    '--+-----------',
    for (final row in ['', ..._gaps])
      '${row.padRight(1)} | ${[for (final column in _columns.split('')) _cells[row + column] ?? ' '].join()}',
  ].join('\n');
}
