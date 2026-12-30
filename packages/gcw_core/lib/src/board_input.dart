/// Eingabe auf einem Spielbrett: ein Kästchen antippen, dann ein Zeichen wählen
/// (`BoardFieldKind`, COMP-012, ADR-0015).
///
/// Der Wert des Feldes ist lesbarer Text, eine Zeile je Reihe und `.` für ein
/// leeres Kästchen. Darum funktionieren Tabs, Verlauf, Links und Server ohne
/// Sonderfall, und man kann ein Rätsel auch einfügen.
library;

import 'painter_scene.dart';

/// Beschreibt das Brett eines `BoardFieldKind`. Ein leeres Kästchen ist `null`.
final class BoardInput {
  /// Namen der Kästchen, Reihe für Reihe; so heißen auch ihre Trefferzonen.
  final List<String> cells;

  /// Liest den Text so weit wie möglich, immer mit allen Kästchen.
  final List<String?> Function(String text) read;
  final String Function(List<String?> values) write;

  /// Zeichnung; [selected] ist das gewählte Kästchen.
  final PainterScene Function(List<String?> values, {String? selected}) scene;

  /// Zeichen zur Auswahl.
  final List<String> keys;

  /// So viele Zeichen passen in ein Kästchen. Bei mehr als einem hängt jede
  /// Taste ihr Zeichen an, sonst ersetzt sie es.
  final int maxLength;

  /// Schaltet ein Kästchen beim Antippen gleich um; dann gibt es keine [keys].
  final String Function(String text, String cell)? toggled;

  /// Hinweis unter dem Text.
  final String helperKey;

  /// Ein Brett mit so vielen Kästchen, dass es die ganze Breite braucht.
  final bool wide;

  const BoardInput({
    required this.cells,
    required this.read,
    required this.write,
    required this.scene,
    this.keys = const [],
    this.maxLength = 1,
    this.toggled,
    this.helperKey = 'board.helper',
    this.wide = false,
  });

  /// Der Text, nachdem [key] in [cell] geschrieben ist.
  String typed(String text, String cell, String key) => _changed(
    text,
    cell,
    (old) => maxLength == 1
        ? key
        : old == null || old == '0'
        ? key
        : old.length < maxLength
        ? '$old$key'
        : old,
  );

  /// Der Text, nachdem das letzte Zeichen in [cell] gelöscht ist.
  String erased(String text, String cell) => _changed(
    text,
    cell,
    (old) =>
        old == null || old.length < 2 ? null : old.substring(0, old.length - 1),
  );

  String _changed(
    String text,
    String cell,
    String? Function(String? old) change,
  ) {
    final values = read(text), index = cells.indexOf(cell);
    values[index] = change(values[index]);
    return values.every((value) => value == null) ? '' : write(values);
  }
}

/// Ein Tool mit `BoardFieldKind`.
abstract interface class HasBoardInput {
  /// [values] sind die Rohwerte des Formulars, weil das Brett von einer Auswahl
  /// abhängen kann.
  BoardInput boardInput(Map<String, Object?> values);
}
