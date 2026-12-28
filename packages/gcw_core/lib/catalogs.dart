/// Verdrahtung der Erweiterungspunkte (ARC-030).
///
/// Hier – außerhalb von `src/` – treffen die generierten Listen auf den
/// Vertrag. `src/` kennt nur den Typ `Catalogs`; diese Datei füllt ihn. App und
/// Server reichen `catalogs` in `RunContext` herein. Ein neues Format, eine
/// neue Einheit oder ein neues Alphabet ändert diese Datei nicht.
library;

import 'alphabet_registry.g.dart';
import 'format_registry.g.dart';
import 'src/coords_types.dart';
import 'src/fields.dart';
import 'unit_registry.g.dart';

export 'format_registry.g.dart' show coordinateFormats;

final Catalogs catalogs = Catalogs(
  coordinateFormats: coordinateFormats,
  unitCategories: unitCategories,
  alphabets: alphabets,
);

CoordinateFormatInfo? coordinateFormatByKey(String key) =>
    catalogs.formatByKey(key);
