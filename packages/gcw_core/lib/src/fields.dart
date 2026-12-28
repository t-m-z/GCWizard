/// Feldmodell des Kerns: Feldarten, Feldbeschreibung, generische Prüfung
/// (ADR-0042, TOOL-004, TOOL-039, TOOL-041, UI-023).
///
/// **Die Idee in einem Satz:** Ein Tool *beschreibt* seine Eingaben als Daten
/// (`FieldSpec`); der Kern *prüft* die Rohwerte einmal zentral und gibt dem
/// Tool typisierte Werte (`FieldValues`). Kein Tool schreibt mehr eigene
/// `if (x is! num)`-Prüfungen.
///
/// Warum so und nicht mit `ToolField<T> extends ValueNotifier` (UI-Spec FW-11)?
/// Ein `ValueNotifier` ist Flutter. Der Kern muss im Server ohne Flutter laufen
/// (P2). Die App hält den Eingabezustand in ihren eigenen Controllern; der Kern
/// kennt nur Beschreibung und Werte. Die Abweichung steht in DELTA-032.
///
/// Sprachliche Hinweise:
/// - `sealed class FieldKind`: Alle Feldarten stehen in **dieser** Datei. Ein
///   `switch` über `FieldKind` (Renderer, OpenAPI, Prüfung) muss jede Art
///   behandeln, sonst meldet der Compiler einen Fehler. So kann niemand eine
///   neue Feldart einführen und eine Stelle vergessen.
/// - `const`-Konstruktoren: Feldbeschreibungen sind Konstanten; sie kosten zur
///   Laufzeit nichts und dürfen in `const`-Listen stehen.
library;

import 'alphabets.dart';
import 'coords.dart';
import 'files.dart';
import 'result.dart';
import 'units.dart';

/// Die Beiträge der Erweiterungspunkte, die die Feldprüfung braucht (ARC-030).
///
/// Warum ein Parameter und kein Import? Die Listen entstehen aus den
/// Tool-Ordnern (generiert). Würde `src/` sie importieren, hinge der innere
/// Kern von seinen Plugins ab (Abhängigkeit nach außen). So reicht sie die
/// Composition Root herein (`catalogs` in `lib/catalogs.dart`), und ein Test
/// kann eigene, kleine Kataloge übergeben.
final class Catalogs {
  final List<CoordinateFormatInfo> coordinateFormats;
  final List<UnitCategory> unitCategories;
  final List<AlphabetInfo> alphabets;
  const Catalogs({
    this.coordinateFormats = const [],
    this.unitCategories = const [],
    this.alphabets = const [],
  });

  /// Standard ohne Wahl des Nutzers: Grad und Dezimalminuten wie in der alten
  /// App. Die Reihenfolge der Liste ist die der Erkennung (EXT-012), darum
  /// taugt ihr erster Eintrag nicht als Standard.
  CoordinateFormatInfo? get defaultFormat =>
      formatByKey('coords_dmm') ?? coordinateFormats.firstOrNull;

  CoordinateFormatInfo? formatByKey(String key) {
    for (final format in coordinateFormats) {
      if (format.key == key) return format;
    }
    return null;
  }
}

/// Ein auswählbarer Wert mit stabiler ID und Textschlüssel.
///
/// Wird für Auswahlfelder, Familienmitglieder und Decoder benutzt. Die `id`
/// steht in Links, Verlauf und REST; der `labelKey` wird übersetzt.
final class Choice {
  final String id;
  final String labelKey;

  /// Stichworte als Textschlüssel; die Suche nutzt sie bei Familienmitgliedern
  /// (EXT-034).
  final List<String> keywords;
  const Choice(this.id, this.labelKey, {this.keywords = const []});
}

/// Die Art eines Eingabefeldes. Jede Art bestimmt drei Dinge:
/// 1. welchen Dart-Typ der Wert hat (Prüfung im Kern),
/// 2. welches Widget die App zeichnet (Renderer im App-Paket),
/// 3. welches JSON-Schema der Server veröffentlicht (OpenAPI).
///
/// Zuordnung zu den Bausteinen der UI-Spezifikation (04-ui-kit):
/// `TextFieldKind` → `GcwTextInput`, `IntegerFieldKind`/`DecimalFieldKind` →
/// `GcwNumberInput`, `FlagFieldKind` → `GcwSwitch`, `ChoiceFieldKind` →
/// `GcwChoice`, `MultiFieldKind` → Mehrfachauswahl, `CoordinateFieldKind` →
/// `GcwCoordinateInput`, `UnitFieldKind` → `GcwUnitInput`,
/// `AlphabetFieldKind` → `GcwAlphabetChoice`, `FileFieldKind` → `GcwFileField`.
sealed class FieldKind {
  const FieldKind();
}

/// Freitext. `multiline` steuert nur die Darstellung.
final class TextFieldKind extends FieldKind {
  final bool multiline;
  const TextFieldKind({this.multiline = false});
}

/// Ganze Zahl (`int`). `1.5` ist ein Fehler, keine stille Rundung (TOOL-041).
final class IntegerFieldKind extends FieldKind {
  final int? min;
  final int? max;
  const IntegerFieldKind({this.min, this.max});
}

/// Kommazahl (`double`). Ganze Zahlen werden angenommen und zu `double`.
final class DecimalFieldKind extends FieldKind {
  const DecimalFieldKind();
}

/// Ja/Nein (`bool`).
final class FlagFieldKind extends FieldKind {
  const FlagFieldKind();
}

/// Genau ein Wert aus einer festen Liste (`String`, eine der `options`-IDs).
final class ChoiceFieldKind extends FieldKind {
  final List<Choice> options;
  const ChoiceFieldKind(this.options);
}

/// Mehrere Werte aus einer festen Liste (`List<String>`).
final class MultiFieldKind extends FieldKind {
  final List<Choice> options;
  const MultiFieldKind(this.options);
}

/// Koordinate als Text. Das Format kommt aus dem Erweiterungspunkt
/// „Koordinatenformate“; zusätzlich gelten die Schlüssel `format`/`subtype`.
final class CoordinateFieldKind extends FieldKind {
  const CoordinateFieldKind();
}

/// Eine Einheit aus dem Erweiterungspunkt „Einheiten“ (`String`, Einheiten-ID).
///
/// Entweder ist die Kategorie fest (`category: 'length'`) oder sie steht in
/// einem anderen Feld (`categoryField: 'category'`, z. B. im Umrechner).
final class UnitFieldKind extends FieldKind {
  final String? category;
  final String? categoryField;
  const UnitFieldKind({this.category, this.categoryField})
    : assert(category != null || categoryField != null);
}

/// Ein Alphabet aus dem Erweiterungspunkt „Alphabete“ (`String`, Alphabet-ID).
final class AlphabetFieldKind extends FieldKind {
  const AlphabetFieldKind();
}

/// Eine Datei (`FileValue`: Name, Bytes, optional MIME; ADR-0052, TOOL-054).
///
/// Filter wie das HTML-Attribut `accept`: Die Datei ist zulässig, wenn **kein**
/// Filter gesetzt ist oder ihre Endung in [extensions] steht **oder** ihr MIME
/// zu [mimeTypes] passt (exakt oder `typ/*`). Endungen klein, ohne Punkt
/// (`png`). Der Filter ist eine Hilfe für Auswahldialog und Eingabeprüfung,
/// **kein** Inhaltstest: Das Tool prüft das Format selbst (TOOL-057).
/// [maxBytes] ist eine harte Grenze (`error_file_too_large`, Server 413).
final class FileFieldKind extends FieldKind {
  final List<String> extensions;
  final List<String> mimeTypes;
  final int? maxBytes;
  const FileFieldKind({
    this.extensions = const [],
    this.mimeTypes = const [],
    this.maxBytes,
  });

  /// Passt die Datei zum Filter? (Ohne Filter immer.)
  bool accepts(FileValue file) {
    if (extensions.isEmpty && mimeTypes.isEmpty) return true;
    if (extensions.contains(file.extension)) return true;
    final mime = file.mime?.toLowerCase();
    if (mime == null) return false;
    return mimeTypes.any(
      (pattern) =>
          pattern == mime ||
          (pattern.endsWith('/*') &&
              mime.startsWith(pattern.substring(0, pattern.length - 1))),
    );
  }
}

/// Beschreibung eines Eingabefeldes.
///
/// `id` ist die stabile Feld-ID: Sie steht in Tabs, Verlauf, Links und REST
/// (U2). Sie darf nie mit `_` beginnen; `_tab` und `_resume` sind reserviert.
final class FieldSpec {
  final String id;
  final String labelKey;
  final FieldKind kind;

  /// Ausdrücklich deklarierter Startwert. Er gilt, wenn der Schlüssel fehlt.
  /// Das ist **kein** stiller Default: Er steht sichtbar in der Definition
  /// und im OpenAPI-Schema.
  final Object? defaultValue;

  const FieldSpec(this.id, this.labelKey, this.kind, {this.defaultValue});
}

/// Reservierte Schlüssel neben den Feld-IDs.
const String memberKey = 'member';
const String modeKey = 'mode';
const String formatKey = 'format';
const String subtypeKey = 'subtype';

/// Schlüssel für Format und Untertyp eines Koordinatenfeldes. Das erste Feld
/// nimmt `format` und `subtype` (TOOL-041). Jedes weitere hat ein eigenes
/// Format (UI-158) unter `<feld>.format` und `<feld>.subtype`.
({String format, String subtype}) coordinateKeys(
  List<FieldSpec> fields,
  FieldSpec field,
) {
  final first = fields.firstWhere((f) => f.kind is CoordinateFieldKind);
  return first.id == field.id
      ? (format: formatKey, subtype: subtypeKey)
      : (format: '${field.id}.$formatKey', subtype: '${field.id}.$subtypeKey');
}

/// Alle Format- und Untertyp-Schlüssel der Koordinatenfelder.
Set<String> allCoordinateKeys(List<FieldSpec> fields) => {
  for (final field in fields)
    if (field.kind is CoordinateFieldKind) ...[
      coordinateKeys(fields, field).format,
      coordinateKeys(fields, field).subtype,
    ],
};

/// Geprüfte, typisierte Eingabewerte. Nur der Kern erzeugt sie (`validate`).
///
/// Die Getter casten ohne erneute Prüfung, weil `validate` den Typ schon
/// sichergestellt hat. Ein falscher Feldname ist ein Programmierfehler und
/// wirft – das findet der erste Test.
final class FieldValues {
  FieldValues._(this._values);

  final Map<String, Object?> _values;

  String text(String id) => _values[id]! as String;
  int integer(String id) => _values[id]! as int;
  double decimal(String id) => _values[id]! as double;
  bool flag(String id) => _values[id]! as bool;
  String choice(String id) => _values[id]! as String;
  List<String> choices(String id) => (_values[id]! as List).cast<String>();
  String unit(String id) => _values[id]! as String;
  String alphabet(String id) => _values[id]! as String;
  FileValue file(String id) => _values[id]! as FileValue;

  /// Gewähltes Familienmitglied (nur bei `FamilyBody`).
  String get member => _values[memberKey]! as String;

  /// `encode` oder `decode` (nur bei Codec-Tools).
  String get mode => _values[modeKey]! as String;

  /// Koordinatenfeld mit seinem Format und Untertyp.
  CoordinateValue coordinate(String id) => _values[id]! as CoordinateValue;

  /// Kopie der Werte, z. B. für Verlauf und Tabs.
  Map<String, Object?> toMap() => {
    for (final MapEntry(:key, :value) in _values.entries)
      key: value is CoordinateValue ? value.text : value,
  };
}

/// Prüft Rohwerte gegen die Feldbeschreibungen (TOOL-039/041).
///
/// [fields] sind die Felder des Bodys, [extraKeys] die zusätzlich erlaubten
/// Schlüssel (`member`, `mode`, `format`, `subtype`) mit ihren erlaubten Werten.
/// Ergebnis ist entweder `Ok(FieldValues)` oder `Err` mit genau **einem**
/// Fehler und dem Feldnamen in `fields.field` – die UI markiert dieses Feld.
Result<FieldValues> validateValues(
  List<FieldSpec> fields,
  Map<String, Object?> raw, {
  List<String>? members,
  bool codec = false,
  Catalogs catalogs = const Catalogs(),
}) {
  final accepted = {
    for (final field in fields) field.id,
    if (members != null) memberKey,
    if (codec) modeKey,
    ...allCoordinateKeys(fields),
  };
  for (final key in raw.keys) {
    if (!accepted.contains(key)) return _error('error_field_unknown', key);
  }

  final out = <String, Object?>{};

  if (members != null) {
    final member = raw[memberKey];
    if (member is! String) return _error('error_field_missing', memberKey);
    if (!members.contains(member)) {
      return _error('error_member_unknown', memberKey, value: member);
    }
    out[memberKey] = member;
  }

  if (codec) {
    final mode = raw[modeKey] ?? 'encode'; // sichtbarer Standard: encode
    if (mode != 'encode' && mode != 'decode') {
      return _error('error_field_type', modeKey);
    }
    out[modeKey] = mode;
  }

  for (final field in fields) {
    final value = raw.containsKey(field.id)
        ? raw[field.id]
        : field.defaultValue;
    if (value == null) return _error('error_field_missing', field.id);
    if (field.kind is CoordinateFieldKind) {
      final checked = _checkCoordinate(
        field,
        coordinateKeys(fields, field),
        value,
        raw,
        catalogs,
        out,
      );
      if (checked case Err(:final error)) return Err(error);
      continue;
    }
    // `out` statt `raw`: So sieht ein Einheitenfeld die schon geprüfte (oder
    // per Startwert gesetzte) Kategorie aus einem früheren Feld.
    final checked = _check(field, value, out, catalogs);
    if (checked case Err(:final error)) return Err(error);
    out[field.id] = (checked as Ok<Object>).value;
  }
  return Ok(FieldValues._(out));
}

/// Prüft ein Koordinatenfeld samt Format und Untertyp und legt alle drei in
/// [out] ab. Fehlt das Format, gilt der Standard der Formatliste; fehlt der
/// Untertyp, der erste des Formats.
Result<void> _checkCoordinate(
  FieldSpec field,
  ({String format, String subtype}) keys,
  Object value,
  Map<String, Object?> raw,
  Catalogs catalogs,
  Map<String, Object?> out,
) {
  if (value is! String) return _error('error_field_type', field.id);
  final key = raw[keys.format] ?? catalogs.defaultFormat?.key;
  final format = key is String ? catalogs.formatByKey(key) : null;
  if (format == null) return _error('error_coordinate_format', keys.format);
  // Untertyp nur, wenn das Format welche hat; sonst ist er ein Fehler.
  final subtype = raw[keys.subtype];
  if (subtype != null && subtype is! String) {
    return _error('error_field_type', keys.subtype);
  }
  if (subtype != null && !format.subtypes.any((s) => s.key == subtype)) {
    return _error('error_choice_unknown', keys.subtype, value: subtype);
  }
  final options = format.options(subtype as String?);
  out[keys.format] = format.key;
  out[keys.subtype] = options.subtype;
  out[field.id] = CoordinateValue(field.id, format, options, value);
  return const Ok(null);
}

/// Prüft einen Wert gegen seine Feldart. Liefert den (ggf. umgewandelten) Wert.
Result<Object> _check(
  FieldSpec field,
  Object value,
  Map<String, Object?> checked,
  Catalogs catalogs,
) {
  final id = field.id;
  switch (field.kind) {
    case CoordinateFieldKind():
      throw StateError('geprüft in _checkCoordinate');
    case TextFieldKind():
      return value is String ? Ok(value) : _error('error_field_type', id);
    case IntegerFieldKind(:final min, :final max):
      if (value is! num) return _error('error_field_type', id);
      if (value is! int) return _error('error_field_integer', id);
      if ((min != null && value < min) || (max != null && value > max)) {
        return _error('error_field_range', id);
      }
      return Ok(value);
    case DecimalFieldKind():
      return value is num
          ? Ok(value.toDouble())
          : _error('error_field_type', id);
    case FlagFieldKind():
      return value is bool ? Ok(value) : _error('error_field_type', id);
    case ChoiceFieldKind(:final options):
      if (value is! String) return _error('error_field_type', id);
      return options.any((o) => o.id == value)
          ? Ok(value)
          : _error('error_choice_unknown', id, value: value);
    case MultiFieldKind(:final options):
      if (value is! List || value.any((v) => v is! String)) {
        return _error('error_field_type', id);
      }
      for (final v in value.cast<String>()) {
        if (!options.any((o) => o.id == v)) {
          return _error('error_choice_unknown', id, value: v);
        }
      }
      return Ok(List<String>.of(value.cast<String>()));
    case UnitFieldKind(:final category, :final categoryField):
      if (value is! String) return _error('error_field_type', id);
      final categoryKey = category ?? checked[categoryField];
      final units = catalogs.unitCategories
          .where((c) => c.key == categoryKey)
          .expand((c) => c.units);
      return units.any((u) => u.key == value)
          ? Ok(value)
          : _error('error_choice_unknown', id, value: value);
    case AlphabetFieldKind():
      if (value is! String) return _error('error_field_type', id);
      return catalogs.alphabets.any((a) => a.key == value)
          ? Ok(value)
          : _error('error_choice_unknown', id, value: value);
    case FileFieldKind(:final maxBytes) && final kind:
      // Ein Verweis, der bis hierher unaufgelöst blieb, ist weg (Neustart,
      // Tab geschlossen): eigener, ruhiger Fehler (NAV-037).
      if (value is AssetRef || (value is Map && value['asset'] != null)) {
        return _error('error_file_gone', id);
      }
      final file = switch (value) {
        FileValue() => value,
        Map() => fileFromJson(value),
        _ => null,
      };
      if (file == null) return _error('error_field_type', id);
      if (maxBytes != null && file.size > maxBytes) {
        return Err(
          AppException(
            'error_file_too_large',
            kind: ErrorKind.limit,
            limitKind: LimitKind.size,
            fields: {'field': id, 'max': maxBytes},
          ),
        );
      }
      return kind.accepts(file)
          ? Ok(file)
          : _error('error_file_type', id, value: file.name);
  }
}

Err<T> _error<T>(String code, String field, {Object? value}) => Err(
  AppException(
    code,
    fields: {'field': field, if (value != null) 'value': value},
  ),
);
