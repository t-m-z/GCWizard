/// Längen auf der Karte in der Einheit aus den Einstellungen.
library;

import 'dart:math';

import 'package:gcw_core/gcw_core.dart';

/// [meters] in [unit], ohne Nullen am Ende. Große Einheiten bekommen mehr
/// Nachkommastellen, damit Kilometer und Meilen noch Meter zeigen.
String lengthNumber(double meters, UnitInfo unit, {int extraDigits = 0}) {
  final text = (meters / unit.factor).toStringAsFixed(
    _digits(unit) + extraDigits,
  );
  return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}

/// Wie [lengthNumber], mit Einheit und festen Stellen. Meter werden ab einem
/// Kilometer zu Kilometern.
String lengthText(double meters, UnitInfo unit) {
  final shown = unit.key == 'meter' && meters >= 1000
      ? catalogs.unitCategories
            .firstWhere((category) => category.key == 'length')
            .unitByKey('kilometer')
      : unit;
  return '${(meters / shown.factor).toStringAsFixed(_digits(shown))} '
      '${shown.symbol}';
}

int _digits(UnitInfo unit) =>
    max(2, (log(unit.factor) / ln10 + 1e-9).floor()).clamp(2, 16);
