/// Eingabezustand **einer** Tool-Seite (ADR-0042, STATE-012, UI-023).
///
/// Warum eine eigene Klasse statt Felder im `State` der Seite? Die Seite soll
/// nur zusammensetzen (SRP). Hier steht alles, was mit Werten zu tun hat:
/// Startwerte, Controller, Umwandlung in Rohwerte für den Kern, Snapshot für
/// Tabs und Verlauf. Das ist ohne Widget testbar (`tool_form_test.dart`).
///
/// Flutter-Begriffe für Einsteiger:
/// - `ChangeNotifier`: ein Objekt, das „ich habe mich geändert“ melden kann
///   (`notifyListeners()`). Widgets hören mit `addListener` oder
///   `ListenableBuilder` zu und bauen sich dann neu.
/// - `TextEditingController`: hält den Text eines `TextField`. Er muss mit
///   `dispose()` freigegeben werden, sonst bleibt Speicher belegt.
///
/// Der Kern prüft die Werte (`validateValues`). Diese Klasse rät nicht und
/// korrigiert nicht: `1,5` wird zu `1.5` (Komma als Dezimaltrenner), `abc`
/// bleibt Text – der Kern meldet dann `error_field_type` für genau dieses Feld.
library;

import 'package:flutter/widgets.dart';
import 'package:gcw_core/gcw_core.dart';

final class ToolForm extends ChangeNotifier {
  ToolForm(
    this.definition, {
    Map<String, Object?> initial = const {},
    CoordinateFormatInfo? defaultCoordinateFormat,
    String? defaultLengthUnit,
    String? defaultEllipsoid,
    AssetStore? files,
  }) : files = files ?? AssetStore(),
       _defaultFormat = defaultCoordinateFormat ?? catalogs.defaultFormat! {
    // Vorgaben für Ellipsoid und Längeneinheit gelten nur für leere Formulare.
    // Ein Link oder ein gespeicherter Stand ohne sie meint WGS84 und Meter.
    final blank = initial.keys.every((key) => key == memberKey);
    for (final field in definition.body.fields) {
      final start = initial[field.id] ?? field.defaultValue;
      switch (field.kind) {
        case FileFieldKind():
          // Nur ein Verweis (NAV-029). Eine rohe `FileValue` (Test, Tool→Tool
          // ohne Rahmen) wird sofort im Speicher des Tabs abgelegt.
          _picked[field.id] = start is FileValue
              ? this.files.put(start)
              : AssetRef.tryParse(start);
        case DateTimeFieldKind():
          _spreadDateTime(field.id, start?.toString() ?? '');
        case TextFieldKind() ||
            DisplayFieldKind() ||
            BoardFieldKind() ||
            IntegerFieldKind() ||
            SeedFieldKind() ||
            DecimalFieldKind() ||
            CoordinateFieldKind():
          _textController(field.id).text = start?.toString() ?? '';
        case MultiFieldKind():
          _picked[field.id] = start is List
              ? start.cast<String>().toSet()
              : <String>{};
        case FlagFieldKind():
          // Aus einem Link kommt der Wert als Text (NAV-003); alles andere
          // als `true`/`false` gilt als nicht angegeben.
          _picked[field.id] = switch (start) {
            bool() => start,
            'true' => true,
            'false' => false,
            _ => field.defaultValue ?? false,
          };
        case ChoiceFieldKind(:final options):
          // Ohne Start zeigt die UI sichtbar die erste Option als gewählt.
          _picked[field.id] = start ?? options.first.id;
        case UnitFieldKind(:final category):
          // Wo Zentimeter vorgegeben sind, etwa bei der Körpergröße, bleiben
          // sie.
          final preset =
              blank && category == 'length' && field.defaultValue == 'meter';
          _picked[field.id] = preset ? defaultLengthUnit ?? start : start;
        case AlphabetFieldKind():
          _picked[field.id] = start ?? alphabets.first.key;
        case EllipsoidFieldKind():
          final value =
              initial[field.id] ??
              (blank ? defaultEllipsoid : null) ??
              Ellipsoid.wgs84.name;
          _picked[field.id] = '$value';
          _showsEllipsoid = {
            '$value',
            ?defaultEllipsoid,
          }.any((name) => name != Ellipsoid.wgs84.name);
      }
    }
    // Einheitenfelder erst danach: Sie brauchen die gewählte Kategorie.
    for (final field in definition.body.fields) {
      if (field.kind is UnitFieldKind) {
        _picked[field.id] ??= unitsFor(field).first.key;
      }
    }
    member = initial[memberKey] as String?;
    mode = initial[modeKey] as String? ?? 'encode';
    for (final field in definition.body.fields) {
      if (field.kind is! CoordinateFieldKind) continue;
      final keys = coordinateKeys(definition.body.fields, field);
      // D2.1: Ohne gespeicherten Wert gilt das Standardformat aus den
      // Einstellungen. Ein unbekanntes Format aus einem Link auch.
      final format = _format(initial[keys.format]) ?? _defaultFormat;
      final subtype = initial[keys.subtype];
      _formats[field.id] = (
        format: format,
        options: format.options(
          format.subtypes.any((s) => s.key == subtype)
              ? subtype as String
              : null,
        ),
      );
      _spreadParts(field.id, _text[field.id]!.text);
    }
  }

  bool _showsEllipsoid = false;

  /// Die Felder, die zu sehen sind: ohne das Ellipsoid, solange überall WGS84
  /// gilt.
  Iterable<FieldSpec> get visibleFields => activeFields.where(
    (field) =>
        _applies(field) &&
        (field.kind is! EllipsoidFieldKind || _showsEllipsoid),
  );

  /// Passt die Auswahl zur Bedingung des Feldes?
  bool _applies(FieldSpec field) => switch (field.when) {
    null => true,
    ShowWhen(field: final id, :final values) => values.contains(_picked[id]),
  };

  /// Womit das Tool rechnet; WGS84, wenn es kein Ellipsoid kennt.
  Ellipsoid get ellipsoid {
    for (final field in activeFields) {
      if (field.kind is! EllipsoidFieldKind) continue;
      return Ellipsoid.tryParse('${_picked[field.id]}') ?? Ellipsoid.wgs84;
    }
    return Ellipsoid.wgs84;
  }

  /// Teilfelder von Datum und Uhrzeit (`id.year` …), in dieser Reihenfolge.
  static const dateTimeParts = [
    'year', 'month', 'day', //
    'hour', 'minute', 'second',
  ];

  static final _dateTimeShape = RegExp(
    r'^(-?[^-]*)-([^-]*)-([^T ]*)(?:[T ]([^:]*):([^:]*):([^:]*))?$',
  );

  /// Verteilt ein Datum auf die Teilfelder, auch ein unvollständiges oder
  /// unmögliches (31. Februar) aus einem gespeicherten Tab. Was gar nicht nach
  /// Datum aussieht, bleibt im ersten Feld sichtbar (DELTA-034).
  void _spreadDateTime(String id, String text) {
    final match = _dateTimeShape.firstMatch(text);
    final values = match == null
        ? [text]
        : [
            for (var i = 1; i <= dateTimeParts.length; i++)
              if (match[i] case final part?)
                '${int.tryParse(part) ?? part}', // ohne führende Null
          ];
    for (final (i, part) in dateTimeParts.indexed) {
      _textController('$id.$part').text = i < values.length ? values[i] : '';
    }
  }

  /// Rohwert aus den Teilfeldern. Hier wird nur zusammengesetzt; ob es den Tag
  /// gibt, prüft der Kern.
  String _dateTimeText(String id, {required bool time}) {
    final [year, month, day, hour, minute, second] = [
      for (final part in dateTimeParts) _text['$id.$part']!.text.trim(),
    ];
    final sign = year.startsWith('-') ? '-' : '';
    final digits = year.isEmpty
        ? ''
        : year.substring(sign.length).padLeft(4, '0');
    String two(String text) => text.length == 1 ? '0$text' : text;
    final date = '$sign$digits-${two(month)}-${two(day)}';
    return time ? '${date}T${two(hour)}:${two(minute)}:${two(second)}' : date;
  }

  /// Felder der gewählten Richtung; ohne Codec sind es alle.
  Iterable<FieldSpec> get activeFields =>
      definition.body.fields.where((f) => f.activeIn(mode));

  /// Ein Wert je Teilfeld, Zahlen nur in Zahlenfeldern?
  static bool _fitsParts(List<String> values, List<CoordinatePart> parts) =>
      values.length == parts.length &&
      parts.indexed.every(
        (e) => e.$2.numeric == (double.tryParse(values[e.$1]) != null),
      );

  /// Format der Einstellungen samt Untertyp.
  final CoordinateFormatInfo _defaultFormat;

  static CoordinateFormatInfo? _format(Object? key) =>
      key is String ? coordinateFormatByKey(key) : null;

  /// Verteilt einen Koordinatentext auf die Teilfelder. Aus einem Link kann
  /// jede Schreibweise des Formats kommen; passt sie nicht Feld für Feld, wird
  /// sie gelesen und neu geschrieben. Unlesbares bleibt im ersten Feld sichtbar.
  void _spreadParts(String id, String text) {
    final (:format, :options) = _formats[id]!;
    if (format.parts.isEmpty || text.trim().isEmpty) return;
    var values = coordinateTokens(text);
    if (!_fitsParts(values, format.parts)) {
      final read = parseCoordinate(format, text.trim(), options);
      values = read == null ? [text] : format.partValues(read, options);
    }
    for (final (i, part) in format.parts.indexed) {
      _textController('$id.${part.id}').text = i < values.length
          ? values[i]
          : '';
    }
  }

  final ToolDefinition definition;

  /// Dateispeicher des Tabs (RAM, NAV-029). Gehört dem Tab, nicht dem Formular.
  final AssetStore files;
  final Map<String, TextEditingController> _text = {};
  final Map<String, Object?> _picked = {};

  /// Familie: gewähltes Mitglied (`null` = Auswahlliste zeigen).
  String? member;

  /// Codec: `encode` oder `decode`.
  late String mode;

  /// Je Koordinatenfeld sein Format mit Untertyp (UI-158).
  final Map<String, ({CoordinateFormatInfo format, CoordinateOptions options})>
  _formats = {};

  CoordinateFormatInfo coordinateFormat(String id) => _formats[id]!.format;
  String? coordinateSubtype(String id) => _formats[id]!.options.subtype;

  /// Controller für Textfelder und Koordinaten-Teilfelder (`id.part`).
  TextEditingController textController(String id) => _textController(id);

  TextEditingController _textController(String id) => _text.putIfAbsent(id, () {
    final controller = TextEditingController();
    // Jede Eingabe meldet sich: Die Seite speichert den Tab entprellt.
    controller.addListener(notifyListeners);
    return controller;
  });

  /// Wert eines Auswahlfeldes (Flag, Choice, Multi, Unit, Alphabet).
  Object? picked(String id) => _picked[id];

  void pick(FieldSpec field, Object? value) {
    _picked[field.id] = value;
    // Kategorie gewechselt → abhängige Einheitenfelder auf die erste Einheit.
    for (final other in definition.body.fields) {
      if (other.kind case UnitFieldKind(:final categoryField)
          when categoryField == field.id) {
        _picked[other.id] = unitsFor(other).first.key;
      }
    }
    notifyListeners();
  }

  /// Lässt sich [field] mit seinem Partner tauschen? Ein leeres Textfeld kann
  /// für einen anderen Wert stehen; dann hätte Tauschen keinen Sinn.
  bool canSwap(FieldSpec field) => [field.id, field.swapWith!].every(
    (id) => _picked[id] != null || (_text[id]?.text.trim() ?? '').isNotEmpty,
  );

  /// Tauscht die Werte von [field] und seinem Partner (`FieldSpec.swapWith`).
  void swap(FieldSpec field) {
    final a = field.id, b = field.swapWith!;
    if (_text[a] case final first?) {
      final text = first.text;
      first.text = _text[b]!.text;
      _text[b]!.text = text;
    } else {
      final value = _picked[a];
      _picked[a] = _picked[b];
      _picked[b] = value;
    }
    notifyListeners();
  }

  /// Gewählte Datei eines `FileFieldKind` als Verweis (`null` = keine).
  AssetRef? fileRef(String id) => _picked[id] as AssetRef?;

  /// Es gibt einen Verweis, aber die Datei ist weg (Neustart, anderer Tab):
  /// die UI sagt „Datei nicht mehr da“ (NAV-037), ohne Fehler-Dialog.
  bool fileGone(String id) {
    final ref = fileRef(id);
    return ref != null && files.resolve(ref) == null;
  }

  /// Legt die Datei im Speicher des Tabs ab und merkt den Verweis; `null`
  /// entfernt die Auswahl. Einzelne Dateien werden **nicht** freigegeben: Ein
  /// Verweis kann schon in einem anderen Frame des Tabs stehen (NAV-036).
  void setFile(FieldSpec field, FileValue? file) {
    _picked[field.id] = file == null ? null : files.put(file);
    notifyListeners();
  }

  /// Setzt Datum und Uhrzeit von außen (eigene Views).
  void setDateTime(String id, String text) => _spreadDateTime(id, text);

  void setMode(String value) {
    mode = value;
    notifyListeners();
  }

  void setMember(String? value) {
    member = value;
    notifyListeners();
  }

  /// Wechselt das Format eines Koordinatenfeldes. Eine lesbare Eingabe wird
  /// umgerechnet, eine unlesbare bleibt nicht stehen: Sie gehörte zum alten
  /// Format.
  void setFormat(String id, CoordinateFormatInfo format, [String? subtype]) {
    final old = _formats[id]!;
    final current = parseCoordinate(
      old.format,
      _coordinateText(id).trim(),
      old.options,
    );
    // Ohne Untertyp gilt der aus den Einstellungen, wenn er dazu passt.
    final options = (format.key == _defaultFormat.key ? _defaultFormat : format)
        .options(subtype);
    _writeCoordinate(id, format, options, current);
  }

  /// Nur der Untertyp: Die Zahlen bleiben, sie gelten jetzt in diesem System.
  void setSubtype(String id, String subtype) {
    final format = _formats[id]!.format;
    _formats[id] = (format: format, options: format.options(subtype));
    notifyListeners();
  }

  /// Übernimmt eine eingefügte Koordinate samt Format (UI-159).
  void setCoordinate(
    String id,
    CoordinateFormatInfo format,
    Coordinate coordinate,
  ) => _writeCoordinate(id, format, format.options(), coordinate);

  /// Setzt [coordinate] und behält das Format des Feldes.
  void moveCoordinate(String id, Coordinate coordinate) {
    final (:format, :options) = _formats[id]!;
    _writeCoordinate(id, format, options, coordinate);
  }

  void _writeCoordinate(
    String id,
    CoordinateFormatInfo format,
    CoordinateOptions options,
    Coordinate? coordinate,
  ) {
    _formats[id] = (format: format, options: options);
    final values = coordinate == null
        ? const <String>[]
        : format.partValues(coordinate, options);
    _textController(id).text = format.parts.isEmpty ? values.join(' ') : '';
    for (final (i, part) in format.parts.indexed) {
      _textController('$id.${part.id}').text = i < values.length
          ? values[i]
          : '';
    }
    notifyListeners();
  }

  String _coordinateText(String id) {
    final parts = _formats[id]!.format.parts;
    if (parts.isEmpty) return _textController(id).text;
    return [for (final part in parts) _textController('$id.${part.id}').text]
        .join(' ');
  }

  /// Einheiten, die ein Einheitenfeld gerade anbietet.
  List<UnitInfo> unitsFor(FieldSpec field) {
    final kind = field.kind as UnitFieldKind;
    final key = kind.category ?? _picked[kind.categoryField];
    return unitCategories.firstWhere((c) => c.key == key).units;
  }

  /// Rohwerte für `ToolEntry.runValues`. Nur Schlüssel, die das Tool annimmt
  /// (TOOL-041); leere Zahlenfelder fehlen, damit Startwert oder
  /// `error_field_missing` greift – nie eine still erfundene `0`.
  ///
  /// Felder, deren Bedingung nicht passt, fehlen: Ein halber Wert in einem
  /// Feld, das niemand sieht, soll keinen Fehler auslösen.
  Map<String, Object?> values() => _values(activeFields.where(_applies));

  Map<String, Object?> _values(Iterable<FieldSpec> fields) {
    final accepted = definition.acceptedKeys;
    return {
      if (accepted.contains(memberKey) && member != null) memberKey: member,
      if (accepted.contains(modeKey)) modeKey: mode,
      for (final field in definition.body.fields)
        if (field.kind is CoordinateFieldKind) ..._formatValues(field),
      for (final field in fields)
        if (_raw(field) case final value?) field.id: value,
    };
  }

  Map<String, Object?> _formatValues(FieldSpec field) {
    final keys = coordinateKeys(definition.body.fields, field);
    return {
      keys.format: coordinateFormat(field.id).key,
      keys.subtype: ?coordinateSubtype(field.id),
    };
  }

  /// Stand für Tabs und Verlauf (STATE-003). Wie [values], nur stehen bei
  /// Dateien die **Verweise** (`AssetRef`) statt der Bytes: Nichts davon
  /// enthält den Dateiinhalt (NAV-029, NAV-035).
  ///
  /// Auch ausgeblendete Felder stehen darin; sie behalten ihren Wert (FW-6).
  Map<String, Object?> snapshot() {
    final out = _values(activeFields);
    for (final field in definition.body.fields) {
      if (field.kind is! FileFieldKind) continue;
      final ref = fileRef(field.id);
      ref == null ? out.remove(field.id) : out[field.id] = ref;
    }
    return out;
  }

  /// Alles steht noch auf den Voreinstellungen, und ein Text, der keine hat,
  /// ist leer. Ein Fehler gleich beim Öffnen hülfe niemandem.
  bool get _untouched {
    var missing = false;
    for (final field in activeFields) {
      if (field.kind is FileFieldKind && fileRef(field.id) != null)
        return false;
      final text = _text[field.id]?.text;
      if (text == null) continue;
      if (text != '${field.defaultValue ?? ''}') return false;
      if (field.kind is TextFieldKind && field.defaultValue == null) {
        missing = true;
      }
    }
    return missing;
  }

  /// Gibt es etwas, das sich zu speichern bzw. zu rechnen lohnt? Eine Datei
  /// zählt nur, solange sie noch da ist (sonst kein Lauf, kein Fehler). Ohne
  /// Startzahl ist noch nicht gewürfelt. Fehlt eine nötige Datei, helfen auch
  /// die Voreinstellungen der anderen Felder nicht.
  bool get hasInput =>
      !_untouched &&
      !activeFields.any(
        (f) => switch (f.kind) {
          FileFieldKind(optional: false) =>
            fileRef(f.id) == null || fileGone(f.id),
          _ => false,
        },
      ) &&
      !activeFields.any(
        (f) => f.kind is SeedFieldKind && _text[f.id]!.text.trim().isEmpty,
      ) &&
      (_text.entries.any(
            (e) =>
                e.value.text.isNotEmpty &&
                activeFields.any((f) => f.id == e.key.split('.').first),
          ) ||
          activeFields.any(
            (f) =>
                f.kind is FileFieldKind &&
                fileRef(f.id) != null &&
                !fileGone(f.id),
          ));

  Object? _raw(FieldSpec field) {
    switch (field.kind) {
      case FileFieldKind():
        // Für den Lauf: die Datei selbst. Ist sie weg, bleibt der Verweis;
        // der Kern meldet dann `error_file_gone` für genau dieses Feld.
        final ref = fileRef(field.id);
        return ref == null ? null : (files.resolve(ref) ?? ref);
      case DateTimeFieldKind(:final time):
        return _dateTimeText(field.id, time: time);
      case TextFieldKind() || DisplayFieldKind() || BoardFieldKind():
        return _text[field.id]!.text;
      case SeedFieldKind(long: true):
        final text = _text[field.id]!.text.trim();
        return text.isEmpty ? null : text;
      case IntegerFieldKind() || SeedFieldKind() || DecimalFieldKind():
        final text = _text[field.id]!.text.trim();
        if (text.isEmpty) return null;
        return num.tryParse(text.replaceAll(',', '.')) ?? text;
      case CoordinateFieldKind():
        final text = _coordinateText(field.id);
        return text.trim().isEmpty ? null : text;
      case MultiFieldKind(:final options):
        final selected = _picked[field.id]! as Set<String>;
        // Reihenfolge der Definition, nicht der Klicks (stabile Ausgabe).
        return [
          for (final o in options)
            if (selected.contains(o.id)) o.id,
        ];
      case FlagFieldKind() ||
          ChoiceFieldKind() ||
          UnitFieldKind() ||
          AlphabetFieldKind():
        return _picked[field.id];
      case EllipsoidFieldKind():
        final value = _picked[field.id];
        return value == Ellipsoid.wgs84.name ? null : value;
    }
  }

  @override
  void dispose() {
    for (final controller in _text.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
