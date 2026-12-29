/// Werte mit Einheit lesen und ausgeben (ARC-027). Gerechnet wird in der
/// Basiseinheit der Kategorie.
library;

import '../../src/output.dart';
import '../../src/run_contract.dart';
import '../../src/units.dart';

UnitInfo unitOf(RunContext ctx, String category, String unit) => ctx
    .catalogs
    .unitCategories
    .firstWhere((entry) => entry.key == category)
    .unitByKey(unit);

/// [value] in der Basiseinheit, zum Beispiel °C, m/s, m³ oder g.
double toBaseUnit(double value, UnitInfo unit) =>
    value * unit.factor + unit.offset;

double fromBaseUnit(double value, UnitInfo unit) =>
    (value - unit.offset) / unit.factor;

/// Kopiert genau, zeigt höchstens drei Nachkommastellen mit Einheit.
TextOutput measureOutput(double base, UnitInfo unit) =>
    numberWithSymbol(fromBaseUnit(base, unit), unit.symbol);

TextOutput numberWithSymbol(double value, String symbol) =>
    TextOutput('$value', display: '${roundedText(value)} $symbol');

/// Höchstens drei Nachkommastellen; sehr kleine Werte mit drei gültigen.
String roundedText(double value) => displayNumber(
  double.parse(
    value == 0 || value.abs() >= 0.1
        ? value.toStringAsFixed(3)
        : value.toStringAsPrecision(3),
  ),
);
