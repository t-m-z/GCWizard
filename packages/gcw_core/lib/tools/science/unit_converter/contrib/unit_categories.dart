/// Beitrag des Umrechners zum Erweiterungspunkt „Einheiten“ (EXT-038).
///
/// Jede Einheit sagt, wie man sie in die Basiseinheit ihrer Kategorie
/// umrechnet: `basis = wert * factor + offset`. Basis für Länge ist der Meter,
/// für Temperatur das Grad Celsius. Eine neue Einheit ist **eine Zeile** hier;
/// eine neue Kategorie ein weiterer `UnitCategory`-Eintrag – auch in einem
/// anderen Tool-Ordner (z. B. „Geschwindigkeit“ im Wetter-Tool).
library;

import '../../../../src/units.dart';

/// Name ist Vertrag mit `tool/gen.dart` (`<camelCase(Punkt)>Contributions`).
const List<UnitCategory> unitCategoriesContributions = [
  UnitCategory('length', 'unit.length', [
    UnitInfo('meter', 'unit.meter', 'm', factor: 1),
    UnitInfo('kilometer', 'unit.kilometer', 'km', factor: 1000),
    UnitInfo('foot', 'unit.foot', 'ft', factor: 0.3048),
    UnitInfo('mile', 'unit.mile', 'mi', factor: 1609.344),
    UnitInfo('nautical_mile', 'unit.nautical_mile', 'sm', factor: 1852),
  ]),
  UnitCategory('temperature', 'unit.temperature', [
    UnitInfo('celsius', 'unit.celsius', '°C', factor: 1),
    // °F → °C: (F − 32) · 5/9 = F · 5/9 − 160/9
    UnitInfo(
      'fahrenheit',
      'unit.fahrenheit',
      '°F',
      factor: 5 / 9,
      offset: -160 / 9,
    ),
    UnitInfo('kelvin', 'unit.kelvin', 'K', factor: 1, offset: -273.15),
  ]),
];
