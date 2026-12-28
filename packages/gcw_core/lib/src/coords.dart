/// Koordinatenformate: Typen, Suche und Parse-Hilfen (TL-114–119, EXT-022).
///
/// Die **Liste** der Formate steht nicht mehr hier, sondern entsteht aus den
/// Beitragsdateien (`tools/**/contrib/coordinate_formats.dart`) über den
/// Generator. Damit ist ein neues Format ein Eintrag im Tool-Ordner (T1).
///
/// Das Eingabe-Widget kennt keine Formate; es liest `coordinateFormats` und
/// rendert die Teilfelder. Ein neues Format braucht keine UI-Änderung.
/// Liste und `coordinateFormatByKey` stehen in `lib/catalogs.dart`, nicht
/// hier: `src/` importiert keine generierten Dateien (ARC-030).
library;

import 'coords_types.dart';

// Typen bleiben über `gcw_core.dart` erreichbar; hier nur weiterreichen.
export 'coords_types.dart';

/// Versucht die ganze Eingabe; im Präfix-Modus auch immer kürzere Anfänge.
(double, double)? parseCoordinate(CoordinateFormatInfo format, String input) {
  final whole = format.parse(input);
  if (whole != null || format.parseMode == CoordinateParseMode.whole) {
    return whole;
  }
  final tokens = _tokens(input);
  for (var length = tokens.length - 1; length > 0; length--) {
    final parsed = format.parse(tokens.take(length).join(' '));
    if (parsed != null) return parsed;
  }
  return null;
}

List<String> _tokens(String input) => input
    .replaceAll('°', ' ')
    .replaceAll('′', ' ')
    .replaceAll('″', ' ')
    .replaceAll("'", ' ')
    .replaceAll('"', ' ')
    .replaceAll(',', ' ')
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .toList();
