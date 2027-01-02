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

  /// Textschlüssel von Beschreibung und Beispiel eines Familienmitglieds;
  /// `null` = das Mitglied hat keinen solchen Text.
  final String? descriptionKey;
  final String? exampleKey;

  const Choice(
    this.id,
    this.labelKey, {
    this.keywords = const [],
    this.descriptionKey,
    this.exampleKey,
  });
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
/// `AlphabetFieldKind` → `GcwAlphabetChoice`, `FileFieldKind` → `GcwFileField`,
/// `DateTimeFieldKind` → `GcwDateTimeInput`, `SeedFieldKind` → `GcwSeedField`,
/// `DisplayFieldKind` → `GcwDisplayField`, `BoardFieldKind` → `GcwBoardField`.
sealed class FieldKind {
  const FieldKind();
}

/// Freitext. `multiline` steuert nur die Darstellung.
///
/// Mit [formula] stehen Formeln darin: Die App bietet dazu die Umschreibungen
/// aus `formula_rewrites.dart` an. Der Wert bleibt ein Text.
final class TextFieldKind extends FieldKind {
  final bool multiline;
  final bool formula;
  const TextFieldKind({this.multiline = false, this.formula = false});
}

/// Ganze Zahl (`int`). `1.5` ist ein Fehler, keine stille Rundung (TOOL-041).
final class IntegerFieldKind extends FieldKind {
  final int? min;
  final int? max;
  const IntegerFieldKind({this.min, this.max});
}

/// Kommazahl (`double`). Ganze Zahlen werden angenommen und zu `double`.
///
/// Mit [compass] ist sie eine Peilung in Grad: Die App bietet dazu die
/// Himmelsrichtungen aus `compass.dart` an. Der Wert bleibt eine Zahl.
final class DecimalFieldKind extends FieldKind {
  final bool compass;
  const DecimalFieldKind({this.compass = false});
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
  /// Das Tool läuft auch ohne Koordinate.
  final bool optional;
  const CoordinateFieldKind({this.optional = false});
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
///
/// Mit [custom] gibt es zusätzlich [customAlphabet]; das Alphabet steht dann in
/// einem eigenen Textfeld des Tools.
final class AlphabetFieldKind extends FieldKind {
  final bool custom;
  const AlphabetFieldKind({this.custom = false});
}

/// Auswahl „eigenes Alphabet“ in [AlphabetFieldKind] und [lettersField].
const customAlphabet = 'custom';

/// Bezugsellipsoid (`String`, siehe `Ellipsoid.tryParse`). Es gilt auch beim
/// Lesen der Koordinatenfelder desselben Tools.
final class EllipsoidFieldKind extends FieldKind {
  const EllipsoidFieldKind();
}

/// Datum und Uhrzeit im gregorianischen Kalender (`String`, ISO 8601 ohne
/// Zeitzone: `2023-06-17T20:24:32`, Jahre vor 0 als `-0044`).
///
/// Die Zeitzone gehört **nicht** in den Wert, sie ist ein eigenes Feld
/// (`timeZoneField`). Ein Startwert ist fest, nie „jetzt“ (ARCH-013).
///
/// Ohne [time] nur das Datum: `2023-06-17`. Eine Uhrzeit darf dabeistehen und
/// zählt nicht, der Wert ist immer 0 Uhr.
final class DateTimeFieldKind extends FieldKind {
  final bool time;
  const DateTimeFieldKind({this.time = true});
}

/// Zeichen aus Segmenten zum Antippen (`String`). Schreibweise und Zeichnung
/// stehen in `display_input.dart`; das Tool liefert sie über `HasDisplayInput`.
final class DisplayFieldKind extends FieldKind {
  const DisplayFieldKind();
}

/// Spielbrett zum Ausfüllen (`String`). Schreibweise und Zeichnung stehen in
/// `board_input.dart`; das Tool liefert sie über `HasBoardInput`.
final class BoardFieldKind extends FieldKind {
  const BoardFieldKind();
}

/// Größte Startzahl: 32 Bit, auf jeder Plattform genau.
const int maxSeed = 0xFFFFFFFF;

/// Startzahl für Zufallswerte (`int`, 0 bis [maxSeed]). Ein Lauf kennt keinen
/// Zufall (RUN-006): Gleiche Startzahl, gleiches Ergebnis. Eine neue wählt die
/// App auf Knopfdruck; darum gibt es keinen Startwert.
///
/// Für Passwörter ist sie zu klein: Alle Startzahlen ließen sich durchprobieren.
/// Mit [long] ist sie 128 Bit groß, als `String` aus 32 Hexadezimalziffern.
final class SeedFieldKind extends FieldKind {
  final bool long;
  const SeedFieldKind({this.long = false});
}

final _longSeed = RegExp(r'^[0-9a-fA-F]{32}$');

/// Das übliche Feld dazu, gleich in allen Tools mit Zufall.
const seedField = FieldSpec('seed', 'seed.label', SeedFieldKind());

/// Auswahl eines Alphabets zum Verschieben von Buchstaben. Die Buchstaben dazu
/// stehen in `domain/alphabets/letters.dart`; `custom` steht für
/// [customLettersField].
const lettersField = FieldSpec(
  'alphabet',
  'letters.alphabet',
  ChoiceFieldKind([
    Choice('az', 'letters.alphabet_az'),
    Choice('de', 'letters.alphabet_de'),
    Choice('da', 'letters.alphabet_da'),
    Choice('en', 'letters.alphabet_en'),
    Choice('fr', 'letters.alphabet_fr'),
    Choice('pl', 'letters.alphabet_pl'),
    Choice('es', 'letters.alphabet_es'),
    Choice('el', 'letters.alphabet_el'),
    Choice('el_accents', 'letters.alphabet_el_accents'),
    Choice('ru', 'letters.alphabet_ru'),
    Choice(customAlphabet, 'letters.alphabet_custom'),
  ]),
  defaultValue: 'az',
);

/// Ellipsoid der Koordinaten-Tools, letztes Feld. Die App zeigt es nur, wenn
/// nicht mit WGS84 gerechnet wird; die Vorgabe steht in den Einstellungen.
const ellipsoidField = FieldSpec(
  'ellipsoid',
  'coord.ellipsoid',
  EllipsoidFieldKind(),
  defaultValue: 'WGS84',
);

/// Eigenes Alphabet, steht im Formular direkt unter [lettersField].
const customLettersField = FieldSpec(
  'custom_alphabet',
  'letters.custom_alphabet',
  TextFieldKind(),
  defaultValue: '',
  when: ShowWhen('alphabet', {customAlphabet}),
);

/// Ausgabe des Scrabble-Spiels; die Steine dazu stehen in
/// `domain/scrabble/sets.dart`.
const scrabbleVersionField = FieldSpec(
  'version',
  'scrabble.version',
  ChoiceFieldKind([
    Choice('en', 'scrabble.version_en'),
    Choice('en_super', 'scrabble.version_en_super'),
    Choice('de', 'scrabble.version_de'),
    Choice('de_gender', 'scrabble.version_de_gender'),
    Choice('de_1955', 'scrabble.version_de_1955'),
    Choice('de_1955_1987', 'scrabble.version_de_1955_1987'),
    Choice('de_north_america', 'scrabble.version_de_north_america'),
    Choice('nl', 'scrabble.version_nl'),
    Choice('fr', 'scrabble.version_fr'),
    Choice('es', 'scrabble.version_es'),
    Choice('es_north_america', 'scrabble.version_es_north_america'),
    Choice('it', 'scrabble.version_it'),
    Choice('cs', 'scrabble.version_cs'),
    Choice('sk', 'scrabble.version_sk'),
    Choice('sk_until_2013', 'scrabble.version_sk_until_2013'),
    Choice('ga', 'scrabble.version_ga'),
    Choice('pl', 'scrabble.version_pl'),
    Choice('pl_until_2000', 'scrabble.version_pl_until_2000'),
    Choice('pt', 'scrabble.version_pt'),
    Choice('fi', 'scrabble.version_fi'),
    Choice('sv', 'scrabble.version_sv'),
    Choice('klingon', 'scrabble.version_klingon'),
  ]),
  defaultValue: 'en',
);

/// Reihenfolge, in der die Zeichen nach dem Schlüssel ein Buchstabenquadrat
/// füllen. Das Quadrat dazu steht in `domain/letter_square/letter_square.dart`.
const squareOrderField = FieldSpec(
  'order',
  'square.order',
  ChoiceFieldKind([
    Choice('az09', 'square.order_az09'),
    Choice('za90', 'square.order_za90'),
    Choice('09az', 'square.order_09az'),
    Choice('90za', 'square.order_90za'),
  ]),
  defaultValue: 'az09',
);

/// Welcher Buchstabe im Quadrat mit 25 Feldern entfällt.
const squareMergeField = FieldSpec(
  'merge',
  'square.merge',
  ChoiceFieldKind([
    Choice('j_i', 'square.merge_j_i'),
    Choice('c_k', 'square.merge_c_k'),
    Choice('w_vv', 'square.merge_w_vv'),
    Choice('no_q', 'square.merge_no_q'),
  ]),
  defaultValue: 'j_i',
);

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

  /// Ohne Datei läuft das Tool auch, mit den Werten der anderen Felder.
  final bool optional;

  /// Gepackten Ton darf der Host vorher entpacken (`src/sound.dart`); das Tool
  /// liest ihn aus `FileValue.wav`.
  final bool sound;
  const FileFieldKind({
    this.extensions = const [],
    this.mimeTypes = const [],
    this.maxBytes,
    this.optional = false,
    this.sound = false,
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

/// Bedingung für ein Feld: Das Auswahl- oder Ja/Nein-Feld [field] hat einen der
/// Werte [values]. Das Feld mit der Bedingung braucht einen Startwert, und das
/// Tool darf seinen Wert sonst nicht beachten (Test `show_when_test.dart`).
final class ShowWhen {
  final String field;
  final Set<Object> values;
  const ShowWhen(this.field, this.values);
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

  /// Nur bei Codec-Tools: Das Feld gehört zu genau einer Richtung (`encode`
  /// oder `decode`), weil beide Richtungen verschiedene Eingaben brauchen.
  /// `null` = beide.
  final String? mode;

  /// Nur bei passender Auswahl von Bedeutung; sonst zeigt die App das Feld
  /// nicht und das Tool rechnet mit [defaultValue]. `null` = immer.
  final ShowWhen? when;

  /// ID eines späteren Feldes derselben Art, mit dem ein Knopf den Wert
  /// tauscht. `null` = kein Knopf.
  final String? swapWith;

  const FieldSpec(
    this.id,
    this.labelKey,
    this.kind, {
    this.defaultValue,
    this.mode,
    this.when,
    this.swapWith,
  });

  /// Gehört das Feld zur Richtung [current]?
  bool activeIn(String? current) => mode == null || mode == current;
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

  /// Datum und Uhrzeit, wie eingegeben. Das Ergebnis trägt `isUtc`, damit keine
  /// Zeitzone des Geräts mitrechnet; eine gewählte Zone verrechnet das Tool.
  DateTime dateTime(String id) => _values[id]! as DateTime;
  FileValue file(String id) => _values[id]! as FileValue;

  /// Datei eines Feldes, das leer bleiben darf.
  FileValue? optionalFile(String id) => _values[id] as FileValue?;

  /// Gewähltes Familienmitglied (nur bei `FamilyBody`).
  String get member => _values[memberKey]! as String;

  /// `encode` oder `decode` (nur bei Codec-Tools).
  String get mode => _values[modeKey]! as String;

  /// Bezugsellipsoid. Koordinatenfelder tragen es schon in ihren Optionen.
  Ellipsoid ellipsoid(String id) => _values[id]! as Ellipsoid;

  /// Koordinatenfeld mit seinem Format und Untertyp.
  CoordinateValue coordinate(String id) => _values[id]! as CoordinateValue;

  /// Koordinate eines Feldes, das leer bleiben darf.
  CoordinateValue? optionalCoordinate(String id) =>
      _values[id] as CoordinateValue?;

  /// Kopie der Werte, z. B. für Verlauf und Tabs.
  Map<String, Object?> toMap() => {
    for (final MapEntry(:key, :value) in _values.entries)
      key: switch (value) {
        CoordinateValue() => value.text,
        DateTime() => formatDateTime(value),
        Ellipsoid() => value.name,
        _ => value,
      },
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
  final Object? mode = codec
      ? raw[modeKey] ?? 'encode'
      : null; // Standard: encode
  if (codec && mode != 'encode' && mode != 'decode') {
    return _error('error_field_type', modeKey);
  }
  final accepted = {
    // Ein Feld der anderen Richtung ist hier unbekannt, nicht nur überflüssig.
    for (final field in fields)
      if (field.activeIn(mode as String?)) field.id,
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
    out[modeKey] = mode;
  }

  // Zuerst das Ellipsoid: Die Koordinatenfelder davor brauchen es zum Lesen.
  var ellipsoid = Ellipsoid.wgs84;
  for (final field in fields) {
    if (field.kind is! EllipsoidFieldKind) continue;
    final value = raw[field.id] ?? field.defaultValue;
    if (value is! String) return _error('error_field_type', field.id);
    final parsed = Ellipsoid.tryParse(value);
    if (parsed == null) return _error('error_ellipsoid', field.id);
    out[field.id] = ellipsoid = parsed;
  }

  for (final field in fields) {
    if (!field.activeIn(mode as String?)) continue;
    if (field.kind is EllipsoidFieldKind) continue;
    final value = raw.containsKey(field.id)
        ? raw[field.id]
        : field.defaultValue;
    if (value == null) {
      if (field.kind
          case FileFieldKind(optional: true) ||
              CoordinateFieldKind(optional: true)) {
        continue;
      }
      return _error('error_field_missing', field.id);
    }
    if (field.kind is CoordinateFieldKind) {
      final checked = _checkCoordinate(
        field,
        coordinateKeys(fields, field),
        value,
        raw,
        catalogs,
        out,
        ellipsoid,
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
  Ellipsoid ellipsoid,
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
  final options = format.options(subtype as String?, ellipsoid);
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
    case CoordinateFieldKind() || EllipsoidFieldKind():
      throw StateError('geprüft in _checkCoordinate');
    case TextFieldKind() || DisplayFieldKind() || BoardFieldKind():
      return value is String ? Ok(value) : _error('error_field_type', id);
    case IntegerFieldKind(:final min, :final max):
      if (value is! num) return _error('error_field_type', id);
      if (value is! int) return _error('error_field_integer', id);
      if ((min != null && value < min) || (max != null && value > max)) {
        return _error('error_field_range', id);
      }
      return Ok(value);
    case SeedFieldKind(long: true):
      if (value is! String) return _error('error_field_type', id);
      return _longSeed.hasMatch(value)
          ? Ok(value.toLowerCase())
          : _error('error_seed_long', id);
    case SeedFieldKind():
      if (value is! num) return _error('error_field_type', id);
      if (value is! int) return _error('error_field_integer', id);
      return value < 0 || value > maxSeed
          ? _error('error_field_range', id)
          : Ok(value);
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
    case AlphabetFieldKind(:final custom):
      if (value is! String) return _error('error_field_type', id);
      if (custom && value == customAlphabet) return Ok(value);
      return catalogs.alphabets.any((a) => a.key == value)
          ? Ok(value)
          : _error('error_choice_unknown', id, value: value);
    case DateTimeFieldKind(:final time):
      if (value is! String) return _error('error_field_type', id);
      final parsed = time ? parseDateTime(value) : parseDate(value);
      return parsed == null ? _error('error_field_date', id) : Ok(parsed);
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

final _dateTime = RegExp(
  r'^([+-]?\d{4,6})-(\d\d)-(\d\d)[T ](\d\d):(\d\d):(\d\d)$',
);

/// Liest `2023-06-17`; eine Uhrzeit dahinter zählt nicht. `null` wie bei
/// [parseDateTime].
DateTime? parseDate(String text) =>
    parseDateTime('${text.trim().split(RegExp('[T ]')).first}T00:00:00');

/// Liest `2023-06-17T20:24:32`. `null`, wenn der Text anders aussieht oder es
/// den Tag oder die Uhrzeit nicht gibt (31. Februar, 25 Uhr): `DateTime` würde
/// sonst still auf den nächsten gültigen Tag weiterzählen.
DateTime? parseDateTime(String text) {
  final match = _dateTime.firstMatch(text.trim());
  if (match == null) return null;
  final [year, month, day, hour, minute, second] = [
    for (var i = 1; i <= 6; i++) int.parse(match[i]!),
  ];
  if (year.abs() > 200000) return null; // Grenze von `DateTime`: ±271821
  final value = DateTime.utc(year, month, day, hour, minute, second);
  return value.year == year &&
          value.month == month &&
          value.day == day &&
          value.hour == hour &&
          value.minute == minute &&
          value.second == second
      ? value
      : null;
}

/// Schreibt Datum und Uhrzeit nach ISO 8601 ohne Zeitzone und ohne Bruchteile.
String formatDateTime(DateTime value, {String separator = 'T'}) {
  String two(int n) => '$n'.padLeft(2, '0');
  final year = '${value.year.abs()}'.padLeft(4, '0');
  return '${value.year < 0 ? '-' : ''}$year-${two(value.month)}-'
      '${two(value.day)}$separator${two(value.hour)}:${two(value.minute)}:'
      '${two(value.second)}';
}

Err<T> _error<T>(String code, String field, {Object? value}) => Err(
  AppException(
    code,
    fields: {'field': field, if (value != null) 'value': value},
  ),
);

/// Feld für die Zeitzone, für Tools mit Datum und Uhrzeit. Der Wert ist die ID
/// eines Eintrags aus [timeZones]. Es sind bewusst nur Abstände zu UTC, keine
/// Orte: Sommerzeitregeln gehören dem Betriebssystem, und der Kern kennt weder
/// Ort noch Uhr (RUN-006).
const timeZoneField = FieldSpec(
  'zone',
  'time_zone',
  ChoiceFieldKind(timeZones),
  defaultValue: 'utc',
);

/// Abstand zu UTC in Minuten zu einer ID aus [timeZones]: `utc_m0330` sind
/// 3 h 30 min westlich, `utc_p0200` 2 h östlich.
Duration timeZoneOffset(String id) {
  if (id == 'utc') return Duration.zero;
  final hours = int.parse(id.substring(5, 7));
  final minutes = int.parse(id.substring(7, 9));
  final offset = Duration(hours: hours, minutes: minutes);
  return id[4] == 'm' ? -offset : offset;
}

const timeZones = [
  Choice('utc_m1200', 'time_zone.utc_m1200'),
  Choice('utc_m1100', 'time_zone.utc_m1100'),
  Choice('utc_m1000', 'time_zone.utc_m1000'),
  Choice('utc_m0930', 'time_zone.utc_m0930'),
  Choice('utc_m0900', 'time_zone.utc_m0900'),
  Choice('utc_m0800', 'time_zone.utc_m0800'),
  Choice('utc_m0700', 'time_zone.utc_m0700'),
  Choice('utc_m0600', 'time_zone.utc_m0600'),
  Choice('utc_m0500', 'time_zone.utc_m0500'),
  Choice('utc_m0400', 'time_zone.utc_m0400'),
  Choice('utc_m0330', 'time_zone.utc_m0330'),
  Choice('utc_m0300', 'time_zone.utc_m0300'),
  Choice('utc_m0230', 'time_zone.utc_m0230'),
  Choice('utc_m0200', 'time_zone.utc_m0200'),
  Choice('utc_m0100', 'time_zone.utc_m0100'),
  Choice('utc', 'time_zone.utc'),
  Choice('utc_p0100', 'time_zone.utc_p0100'),
  Choice('utc_p0200', 'time_zone.utc_p0200'),
  Choice('utc_p0300', 'time_zone.utc_p0300'),
  Choice('utc_p0330', 'time_zone.utc_p0330'),
  Choice('utc_p0400', 'time_zone.utc_p0400'),
  Choice('utc_p0430', 'time_zone.utc_p0430'),
  Choice('utc_p0500', 'time_zone.utc_p0500'),
  Choice('utc_p0530', 'time_zone.utc_p0530'),
  Choice('utc_p0545', 'time_zone.utc_p0545'),
  Choice('utc_p0600', 'time_zone.utc_p0600'),
  Choice('utc_p0630', 'time_zone.utc_p0630'),
  Choice('utc_p0700', 'time_zone.utc_p0700'),
  Choice('utc_p0800', 'time_zone.utc_p0800'),
  Choice('utc_p0900', 'time_zone.utc_p0900'),
  Choice('utc_p0930', 'time_zone.utc_p0930'),
  Choice('utc_p1000', 'time_zone.utc_p1000'),
  Choice('utc_p1030', 'time_zone.utc_p1030'),
  Choice('utc_p1100', 'time_zone.utc_p1100'),
  Choice('utc_p1200', 'time_zone.utc_p1200'),
  Choice('utc_p1245', 'time_zone.utc_p1245'),
  Choice('utc_p1300', 'time_zone.utc_p1300'),
  Choice('utc_p1345', 'time_zone.utc_p1345'),
  Choice('utc_p1400', 'time_zone.utc_p1400'),
];

// Gemeinsame Felder der Stromchiffren (RC4, Rabbit).

const byteCipherAuto = 'auto', byteCipherText = 'text';

const _byteFormats = [
  Choice(byteCipherText, 'byte_cipher.format_text'),
  Choice('hex', 'byte_cipher.format_hex'),
  Choice('binary', 'byte_cipher.format_binary'),
  Choice('decimal', 'byte_cipher.format_decimal'),
];
const _byteInputFormats = ChoiceFieldKind([
  Choice(byteCipherAuto, 'byte_cipher.format_auto'),
  ..._byteFormats,
]);

const byteCipherInputFormat = FieldSpec(
  'input_format',
  'byte_cipher.input_format',
  _byteInputFormats,
  defaultValue: byteCipherAuto,
);
const byteCipherKey = FieldSpec('key', 'byte_cipher.key', TextFieldKind());
const byteCipherKeyFormat = FieldSpec(
  'key_format',
  'byte_cipher.key_format',
  _byteInputFormats,
  defaultValue: byteCipherAuto,
);
const byteCipherIv = FieldSpec(
  'iv',
  'byte_cipher.iv',
  TextFieldKind(),
  defaultValue: '',
);
const byteCipherIvFormat = FieldSpec(
  'iv_format',
  'byte_cipher.iv_format',
  _byteInputFormats,
  defaultValue: byteCipherAuto,
);
const byteCipherOutputFormat = FieldSpec(
  'output_format',
  'byte_cipher.output_format',
  ChoiceFieldKind(_byteFormats),
  defaultValue: byteCipherText,
);

/// Eine der Buchstabiertafeln aus `domain/spelling_alphabets/`.
const spellingAlphabetField = FieldSpec(
  'alphabet',
  'spelling_alphabets.alphabet',
  ChoiceFieldKind([
    Choice('apco_1967', 'spelling_alphabets.apco_1967'),
    Choice('apco_1974', 'spelling_alphabets.apco_1974'),
    Choice('arrl_1930', 'spelling_alphabets.arrl_1930'),
    Choice('arrl_1936', 'spelling_alphabets.arrl_1936'),
    Choice('arrl_1946', 'spelling_alphabets.arrl_1946'),
    Choice('arrl_1970', 'spelling_alphabets.arrl_1970'),
    Choice('arrl_dx', 'spelling_alphabets.arrl_dx'),
    Choice('belgium_dutch', 'spelling_alphabets.belgium_dutch'),
    Choice('belgium_french', 'spelling_alphabets.belgium_french'),
    Choice('brazil', 'spelling_alphabets.brazil'),
    Choice('denmark', 'spelling_alphabets.denmark'),
    Choice('germany_1950', 'spelling_alphabets.germany_1950'),
    Choice('germany_2022', 'spelling_alphabets.germany_2022'),
    Choice('gdr', 'spelling_alphabets.gdr'),
    Choice('esperanto', 'spelling_alphabets.esperanto'),
    Choice('finland', 'spelling_alphabets.finland'),
    Choice('france', 'spelling_alphabets.france'),
    Choice('greece', 'spelling_alphabets.greece'),
    Choice('greece_latin', 'spelling_alphabets.greece_latin'),
    Choice('icao_1947', 'spelling_alphabets.icao_1947'),
    Choice('italy', 'spelling_alphabets.italy'),
    Choice('itu_1927', 'spelling_alphabets.itu_1927'),
    Choice('yugoslavia', 'spelling_alphabets.yugoslavia'),
    Choice('quebec', 'spelling_alphabets.quebec'),
    Choice('nato', 'spelling_alphabets.nato'),
    Choice('netherlands', 'spelling_alphabets.netherlands'),
    Choice('norway', 'spelling_alphabets.norway'),
    Choice('austria', 'spelling_alphabets.austria'),
    Choice('poland', 'spelling_alphabets.poland'),
    Choice('lapd', 'spelling_alphabets.lapd'),
    Choice('portugal', 'spelling_alphabets.portugal'),
    Choice('romania', 'spelling_alphabets.romania'),
    Choice('russia', 'spelling_alphabets.russia'),
    Choice('russia_latin', 'spelling_alphabets.russia_latin'),
    Choice('sweden', 'spelling_alphabets.sweden'),
    Choice('switzerland_french', 'spelling_alphabets.switzerland_french'),
    Choice('serbia', 'spelling_alphabets.serbia'),
    Choice('slovenia', 'spelling_alphabets.slovenia'),
    Choice('spain', 'spelling_alphabets.spain'),
    Choice('czechia', 'spelling_alphabets.czechia'),
    Choice('turkey', 'spelling_alphabets.turkey'),
    Choice('us_navy_1908_1', 'spelling_alphabets.us_navy_1908_1'),
    Choice('us_navy_1908_2', 'spelling_alphabets.us_navy_1908_2'),
    Choice('us_navy_1920', 'spelling_alphabets.us_navy_1920'),
    Choice('us_navy_1942', 'spelling_alphabets.us_navy_1942'),
  ]),
  defaultValue: 'nato',
);

/// Sprache der Zahlwörter aus `domain/phone_keys/`.
const phoneWordLanguageField = FieldSpec(
  'language',
  'phone_keys.language',
  ChoiceFieldKind([
    Choice('danish', 'phone_keys.danish'),
    Choice('german', 'phone_keys.german'),
    Choice('english', 'phone_keys.english'),
    Choice('esperanto', 'phone_keys.esperanto'),
    Choice('french', 'phone_keys.french'),
    Choice('italian', 'phone_keys.italian'),
    Choice('latin', 'phone_keys.latin'),
    Choice('dutch', 'phone_keys.dutch'),
    Choice('norwegian', 'phone_keys.norwegian'),
    Choice('polish', 'phone_keys.polish'),
    Choice('portuguese', 'phone_keys.portuguese'),
    Choice('russian', 'phone_keys.russian'),
    Choice('swedish', 'phone_keys.swedish'),
    Choice('solresol', 'phone_keys.solresol'),
    Choice('spanish', 'phone_keys.spanish'),
    Choice('volapuk', 'phone_keys.volapuk'),
  ]),
  defaultValue: 'german',
);

/// Sprache der Zahlwörter aus `domain/numeral_words/`.
const numeralWordLanguageField = FieldSpec(
  'language',
  'numeral_words.language',
  ChoiceFieldKind([
    Choice('greek_old', 'numeral_words.greek_old'),
    Choice('greek_old_latin', 'numeral_words.greek_old_latin'),
    Choice('amharic', 'numeral_words.amharic'),
    Choice('basque', 'numeral_words.basque'),
    Choice('breton', 'numeral_words.breton'),
    Choice('bulgarian', 'numeral_words.bulgarian'),
    Choice('bulgarian_latin', 'numeral_words.bulgarian_latin'),
    Choice('ceqli', 'numeral_words.ceqli'),
    Choice('chinese', 'numeral_words.chinese'),
    Choice('chinese_finance', 'numeral_words.chinese_finance'),
    Choice('chinese_pinyin', 'numeral_words.chinese_pinyin'),
    Choice('chinese_zhuyin', 'numeral_words.chinese_zhuyin'),
    Choice('danish', 'numeral_words.danish'),
    Choice('german', 'numeral_words.german'),
    Choice('dothraki', 'numeral_words.dothraki'),
    Choice('english', 'numeral_words.english'),
    Choice('esperanto', 'numeral_words.esperanto'),
    Choice('finnish', 'numeral_words.finnish'),
    Choice('french', 'numeral_words.french'),
    Choice('greek', 'numeral_words.greek'),
    Choice('greek_latin', 'numeral_words.greek_latin'),
    Choice('indonesian', 'numeral_words.indonesian'),
    Choice('italian', 'numeral_words.italian'),
    Choice('japanese', 'numeral_words.japanese'),
    Choice('japanese_latin', 'numeral_words.japanese_latin'),
    Choice('klingon', 'numeral_words.klingon'),
    Choice('korean_hangul', 'numeral_words.korean_hangul'),
    Choice('korean_hanja', 'numeral_words.korean_hanja'),
    Choice('korean_latin', 'numeral_words.korean_latin'),
    Choice('latin', 'numeral_words.latin'),
    Choice('lojban', 'numeral_words.lojban'),
    Choice('maori', 'numeral_words.maori'),
    Choice('mapudungun', 'numeral_words.mapudungun'),
    Choice('megleno_romanian', 'numeral_words.megleno_romanian'),
    Choice('minion', 'numeral_words.minion'),
    Choice('navi', 'numeral_words.navi'),
    Choice('dutch', 'numeral_words.dutch'),
    Choice('lower_sorbian', 'numeral_words.lower_sorbian'),
    Choice('norwegian', 'numeral_words.norwegian'),
    Choice('upper_sorbian', 'numeral_words.upper_sorbian'),
    Choice('persian', 'numeral_words.persian'),
    Choice('polish', 'numeral_words.polish'),
    Choice('portuguese', 'numeral_words.portuguese'),
    Choice('quechua', 'numeral_words.quechua'),
    Choice('romanian', 'numeral_words.romanian'),
    Choice('russian', 'numeral_words.russian'),
    Choice('russian_latin', 'numeral_words.russian_latin'),
    Choice('swedish', 'numeral_words.swedish'),
    Choice('scots', 'numeral_words.scots'),
    Choice('shadok', 'numeral_words.shadok'),
    Choice('sino_korean_hangul', 'numeral_words.sino_korean_hangul'),
    Choice('sino_korean_latin', 'numeral_words.sino_korean_latin'),
    Choice('sino_vietnamese', 'numeral_words.sino_vietnamese'),
    Choice('slovak', 'numeral_words.slovak'),
    Choice('solresol', 'numeral_words.solresol'),
    Choice('spanish', 'numeral_words.spanish'),
    Choice('tamil', 'numeral_words.tamil'),
    Choice('thai', 'numeral_words.thai'),
    Choice('thai_latin', 'numeral_words.thai_latin'),
    Choice('czech', 'numeral_words.czech'),
    Choice('turkish', 'numeral_words.turkish'),
    Choice('hungarian', 'numeral_words.hungarian'),
    Choice('vietnamese', 'numeral_words.vietnamese'),
    Choice('vietnamese_nom', 'numeral_words.vietnamese_nom'),
    Choice('vietnamese_han', 'numeral_words.vietnamese_han'),
    Choice('volapuk', 'numeral_words.volapuk'),
  ]),
  defaultValue: 'german',
);

/// Ganze Zahlwörter oder auch Teile von Wörtern.
const numeralWordSearchField = FieldSpec(
  'search',
  'numeral_words.search',
  ChoiceFieldKind([
    Choice('whole', 'numeral_words.whole'),
    Choice('parts', 'numeral_words.parts'),
  ]),
  defaultValue: 'whole',
);

/// Lufttemperatur, Einheit und Luftfeuchtigkeit der Wetter-Rechner.
const temperatureField = FieldSpec(
  'temperature',
  'weather.temperature',
  DecimalFieldKind(),
  defaultValue: 30.0,
);

const temperatureUnitField = FieldSpec(
  'temperature_unit',
  'weather.temperature_unit',
  UnitFieldKind(category: 'temperature'),
  defaultValue: 'celsius',
);

const humidityField = FieldSpec(
  'humidity',
  'weather.humidity',
  DecimalFieldKind(),
  defaultValue: 60.0,
);

const outputTemperatureUnitField = FieldSpec(
  'output_unit',
  'weather.output_unit',
  UnitFieldKind(category: 'temperature'),
  defaultValue: 'celsius',
);
