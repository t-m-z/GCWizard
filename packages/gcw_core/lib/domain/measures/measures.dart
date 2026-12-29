/// Werte mit Einheit lesen und ausgeben (ARC-027). Gerechnet wird in der
/// Basiseinheit der Kategorie.
library;

import '../../src/output.dart';
import '../../src/result.dart';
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

/// Auf [digits] Nachkommastellen gerundet, ohne Nullen am Ende.
String decimalText(double value, int digits) {
  final text = value.toStringAsFixed(digits);
  if (text.contains('e') || !text.contains('.')) return text;
  final short = text.replaceFirst(RegExp(r'\.?0+$'), '');
  return short == '-0' ? '0' : short;
}

/// Fehler, wenn einer der Werte negativ ist. Der Schlüssel ist das Feld.
AppException? negativeValue(Map<String, double> values) {
  for (final MapEntry(key: field, :value) in values.entries) {
    if (!(value >= 0)) {
      return AppException('error_measures_negative', fields: {'field': field});
    }
  }
  return null;
}

/// Das Ergebnis, oder ein Fehler, wenn durch 0 geteilt wurde und Ähnliches.
Result<double> definedValue(double value) => value.isFinite
    ? Ok(value)
    : const Err(AppException('error_measures_undefined'));
