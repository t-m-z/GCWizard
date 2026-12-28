/// Erweiterungspunkt „Einheiten“ (EXT-038, ADR-0042).
///
/// Im Bestand gibt es 16 Einheiten-Kategorien (`unit_converter/logic/`), die
/// von über zehn Tools genutzt werden (Entfernungen in Koordinaten-Tools,
/// Temperaturen in Wetter-Tools …). Im Neubau ist eine Kategorie **reine
/// Daten** in einer Beitragsdatei `contrib/unit_categories.dart` irgendeines
/// Tool-Ordners. Der Generator sammelt alle Beiträge in `unitCategories`;
/// jedes Tool kann sie über ein Feld `UnitFieldKind` nutzen.
///
/// Umrechnung: Jede Einheit beschreibt, wie man sie in die Basiseinheit der
/// Kategorie umrechnet: `basis = wert * factor + offset`. Das deckt lineare
/// Einheiten (Meter, Meile: nur `factor`) und verschobene Skalen (Grad
/// Celsius/Fahrenheit: `factor` und `offset`) ab – ohne Funktion im Datensatz.
/// Darum dürfen Kategorien ins Startbundle und in die Definition.
library;

/// Eine Einheit. `key` ist stabil (Links, Verlauf, REST).
final class UnitInfo {
  final String key;
  final String labelKey;
  final String symbol;
  final double factor;
  final double offset;
  const UnitInfo(
    this.key,
    this.labelKey,
    this.symbol, {
    required this.factor,
    this.offset = 0,
  });
}

/// Eine Kategorie (Länge, Temperatur …) mit ihren Einheiten.
final class UnitCategory {
  final String key;
  final String labelKey;
  final List<UnitInfo> units;
  const UnitCategory(this.key, this.labelKey, this.units);

  UnitInfo unitByKey(String key) => units.firstWhere((u) => u.key == key);
}

/// Rechnet [value] von [from] nach [to] um (beide aus derselben Kategorie).
double convertUnit(double value, UnitInfo from, UnitInfo to) {
  final base = value * from.factor + from.offset;
  return (base - to.offset) / to.factor;
}
