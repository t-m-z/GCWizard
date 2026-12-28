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
    String? defaultCoordinateFormat,
    AssetStore? files,
  }) : files = files ?? AssetStore() {
    for (final field in definition.body.fields) {
      final start = initial[field.id] ?? field.defaultValue;
      switch (field.kind) {
        case FileFieldKind():
          // Nur ein Verweis (NAV-029). Eine rohe `FileValue` (Test, Tool→Tool
          // ohne Rahmen) wird sofort im Speicher des Tabs abgelegt.
          _picked[field.id] = start is FileValue
              ? this.files.put(start)
              : AssetRef.tryParse(start);
        case TextFieldKind() ||
            IntegerFieldKind() ||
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
        case UnitFieldKind():
          _picked[field.id] = start;
        case AlphabetFieldKind():
          _picked[field.id] = start ?? alphabets.first.key;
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
    // D2.1: Ohne gespeicherten Wert gilt das Standardformat aus den Einstellungen.
    format =
        initial[formatKey] as String? ??
        defaultCoordinateFormat ??
        coordinateFormats.first.key;
    subtype = initial[subtypeKey] as String? ?? _firstSubtype(format);
    // Gespeicherte Koordinate (ein Text) zurück in die Teilfelder verteilen.
    final parts = coordinateFormatByKey(format)?.parts ?? const [];
    for (final field in definition.body.fields) {
      if (field.kind is! CoordinateFieldKind || parts.isEmpty) continue;
      final tokens = _text[field.id]!.text.trim().split(RegExp(r'\s+'));
      if (tokens.length != parts.length) continue;
      for (var i = 0; i < parts.length; i++) {
        textController('${field.id}.${parts[i].id}').text = tokens[i];
      }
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

  /// Koordinatenfelder: Format und Untertyp.
  late String format;
  String? subtype;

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

  void setMode(String value) {
    mode = value;
    notifyListeners();
  }

  void setMember(String? value) {
    member = value;
    notifyListeners();
  }

  void setFormat(String value) {
    format = value;
    subtype = _firstSubtype(value);
    notifyListeners();
  }

  void setSubtype(String value) {
    subtype = value;
    notifyListeners();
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
  Map<String, Object?> values() {
    final accepted = definition.acceptedKeys;
    return {
      if (accepted.contains(memberKey) && member != null) memberKey: member,
      if (accepted.contains(modeKey)) modeKey: mode,
      if (accepted.contains(formatKey)) formatKey: format,
      if (accepted.contains(subtypeKey) && subtype != null) subtypeKey: subtype,
      for (final field in definition.body.fields)
        if (_raw(field) case final value?) field.id: value,
    };
  }

  /// Stand für Tabs und Verlauf (STATE-003). Wie [values], nur stehen bei
  /// Dateien die **Verweise** (`AssetRef`) statt der Bytes: Nichts davon
  /// enthält den Dateiinhalt (NAV-029, NAV-035).
  Map<String, Object?> snapshot() {
    final out = values();
    for (final field in definition.body.fields) {
      if (field.kind is! FileFieldKind) continue;
      final ref = fileRef(field.id);
      ref == null ? out.remove(field.id) : out[field.id] = ref;
    }
    return out;
  }

  /// Gibt es etwas, das sich zu speichern bzw. zu rechnen lohnt? Eine Datei
  /// zählt nur, solange sie noch da ist (sonst kein Lauf, kein Fehler).
  bool get hasInput =>
      _text.values.any((c) => c.text.isNotEmpty) ||
      definition.body.fields.any(
        (f) =>
            f.kind is FileFieldKind && fileRef(f.id) != null && !fileGone(f.id),
      );

  Object? _raw(FieldSpec field) {
    switch (field.kind) {
      case FileFieldKind():
        // Für den Lauf: die Datei selbst. Ist sie weg, bleibt der Verweis;
        // der Kern meldet dann `error_file_gone` für genau dieses Feld.
        final ref = fileRef(field.id);
        return ref == null ? null : (files.resolve(ref) ?? ref);
      case TextFieldKind():
        return _text[field.id]!.text;
      case IntegerFieldKind() || DecimalFieldKind():
        final text = _text[field.id]!.text.trim();
        if (text.isEmpty) return null;
        return num.tryParse(text.replaceAll(',', '.')) ?? text;
      case CoordinateFieldKind():
        final parts = coordinateFormatByKey(format)?.parts ?? const [];
        if (parts.isEmpty) return _text[field.id]!.text;
        return [
          for (final part in parts)
            textController('${field.id}.${part.id}').text,
        ].join(' ');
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
    }
  }

  String? _firstSubtype(String key) {
    final subtypes = coordinateFormatByKey(key)?.subtypes ?? const [];
    return subtypes.isEmpty ? null : subtypes.first;
  }

  @override
  void dispose() {
    for (final controller in _text.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
