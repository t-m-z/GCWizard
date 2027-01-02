/// Renderer für Eingabefelder (UI-023, UIX-KIT-015, ADR-0042).
///
/// Jede Feldart des Kerns hat genau eine Darstellung. Die Tool-Seite
/// unterscheidet nicht selbst, sondern ruft `buildField`. Zuordnung zu den
/// Bausteinen der UI-Spezifikation (`04-ui-kit.md`):
///
/// | Feldart (Kern)        | Widget hier                    | UI-Kit              |
/// |-----------------------|--------------------------------|---------------------|
/// | `TextFieldKind`       | `TextField`                    | `GcwTextInput`      |
/// | … mit Quelltext       | `GcwCodeEditor`                | `GcwCodeEditor`     |
/// | … mit `formula`       | `GcwFormulaRewrites` darunter  | `GcwTextInput`      |
/// | `IntegerFieldKind`    | `TextField` (Ziffern)          | `GcwNumberInput`    |
/// | `DecimalFieldKind`    | `TextField` (Dezimal)          | `GcwNumberInput`    |
/// | … mit `compass`       | `GcwCompassField`              | `GcwNumberInput`    |
/// | `FlagFieldKind`       | `SwitchListTile`               | `GcwSwitch`         |
/// | `ChoiceFieldKind`     | `SegmentedButton` / Dropdown   | `GcwChoice`         |
/// | `MultiFieldKind`      | `GcwMultiSelectField`          | Mehrfachauswahl     |
/// | `CoordinateFieldKind` | `GcwCoordinateField`           | Koordinateneingabe  |
/// | `UnitFieldKind`       | Dropdown mit Symbol            | `GcwUnitInput`      |
/// | `AlphabetFieldKind`   | Dropdown                       | `GcwAlphabetChoice` |
/// | `FileFieldKind`       | `GcwFileField` (Port)          | Dateiauswahl        |
/// | `DateTimeFieldKind`   | `GcwDateTimeField`             | `GcwDateTimeInput`  |
/// | `SeedFieldKind`       | `GcwSeedField`                 | `GcwNumberInput`    |
/// | `DisplayFieldKind`    | `GcwDisplayField`              | `GcwPainter`        |
/// | `BoardFieldKind`      | `GcwBoardField`                | `GcwPainter`        |
///
/// Ein Rahmen- oder Theme-Wechsel ändert nur diese Datei und `theme.dart`,
/// nie einen Tool-Ordner (U1, Szenario 13).
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import '../file_picker_port.dart';
import '../l10n.dart';
import '../location_port.dart';
import '../tokens.dart';
import '../tool_form.dart';
import 'board_field.dart';
import 'compass_field.dart';
import 'coordinate_field.dart';
import 'date_time_field.dart';
import 'display_field.dart';
import 'file_field.dart';
import 'multi_select_field.dart';
import 'seed_field.dart';
import '../ui_kit/gcw_choice.dart';
import '../ui_kit/gcw_code_editor.dart';
import '../ui_kit/gcw_ellipsoid_choice.dart';
import '../ui_kit/gcw_formula_rewrites.dart';
import '../ui_kit/gcw_key_pad.dart';
import '../ui_kit/gcw_text_input.dart';

/// Alles, was ein Renderer braucht – bewusst schmal (Interface Segregation).
final class FieldRenderContext {
  const FieldRenderContext({
    required this.field,
    required this.form,
    required this.locale,
    required this.clipboard,
    this.error,
    this.filePicker = const UnwiredFilePicker(),
    this.newSeed = randomSeed,
    this.displayInput,
    this.boardInput,
    this.location,
    this.keyPad,
    this.codeSigns,
  });

  /// Befehle im Quelltext für `TextFieldKind`, vom Tool.
  final CodeSigns? codeSigns;

  /// Tasten unter dem Feld für `TextFieldKind`, vom Tool.
  final KeyPad? keyPad;

  /// Eigener Standort für `CoordinateFieldKind`; `null` = kein Knopf dafür.
  final LocationPort? location;

  /// Spielbrett für `BoardFieldKind`, vom Tool.
  final BoardInput? boardInput;

  /// Zeichnung zum Antippen für `DisplayFieldKind`, vom Tool.
  final DisplayInput? displayInput;

  /// Dateiauswahl für `FileFieldKind` (UI-029).
  final FilePickerPort filePicker;

  /// Neue Startzahl für `SeedFieldKind`.
  final SeedSource newSeed;

  final FieldSpec field;
  final ToolForm form;
  final String locale;

  /// App-Zwischenablage für das Kontextmenü der Textfelder (UI-027).
  final ClipboardService clipboard;

  /// Fehler, wenn der Kern **dieses** Feld beanstandet hat (ERR-006).
  final AppException? error;

  String text(String key) => tr(locale, key);
  String? get errorText => error == null ? null : errorMessage(locale, error!);
}

/// Wählt den Renderer zur Feldart.
///
/// Warum ein `switch` und keine `Map<Type, …>`? `FieldKind` ist `sealed`. Der
/// Compiler kennt alle Varianten und **bricht den Build**, wenn eine neue
/// Feldart hier fehlt. Eine Map würde erst zur Laufzeit scheitern.
Widget buildField(FieldRenderContext c) => c.field.swapWith == null
    ? _buildField(c)
    : Row(
        children: [
          Expanded(child: _buildField(c)),
          IconButton(
            key: ValueKey('swap:${c.field.id}'),
            tooltip: c.text('field.swap'),
            icon: const Icon(Icons.swap_vert),
            onPressed: c.form.canSwap(c.field)
                ? () => c.form.swap(c.field)
                : null,
          ),
        ],
      );

Widget _buildField(FieldRenderContext c) => switch (c.field.kind) {
  TextFieldKind() when c.codeSigns != null => GcwCodeEditor(
    key: ValueKey('field:${c.field.id}'),
    controller: c.form.textController(c.field.id),
    label: c.text(c.field.labelKey),
    locale: c.locale,
    clipboard: c.clipboard,
    language: GcwCodeLanguage.signs(c.codeSigns!),
    wrap: false, // Der Platz eines Zeichens in der Zeile zählt.
    errorText: c.errorText,
  ),
  TextFieldKind(formula: true, :final multiline) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _textInput(c, singleLine: !multiline),
      const SizedBox(height: GcwMetrics.space8),
      GcwFormulaRewrites(
        controller: c.form.textController(c.field.id),
        locale: c.locale,
      ),
    ],
  ),
  TextFieldKind(:final multiline) => _withKeyPad(
    c,
    _textInput(c, singleLine: !multiline),
  ),
  // Zahlen: Der Filter lässt Ziffern, Komma, Punkt und Minus zu. `1,5` in
  // einem Ganzzahlfeld erreicht so den Kern, der es sichtbar ablehnt (TOOL-041).
  IntegerFieldKind(:final min, :final max) => _textInput(
    c,
    type: GcwInputType.decimal,
    helper: (min != null || max != null)
        ? '${min ?? '…'} – ${max ?? '…'}'
        : null,
  ),
  DecimalFieldKind(compass: false) => _textInput(c, type: GcwInputType.decimal),
  DecimalFieldKind(compass: true) => GcwCompassField(
    controller: c.form.textController(c.field.id),
    locale: c.locale,
    input: (direction) =>
        _textInput(c, type: GcwInputType.decimal, helper: direction),
  ),
  FlagFieldKind() => _withError(
    c,
    SwitchListTile(
      key: ValueKey('field:${c.field.id}'),
      contentPadding: EdgeInsets.zero,
      title: Text(c.text(c.field.labelKey)),
      value: c.form.picked(c.field.id)! as bool,
      onChanged: (value) => c.form.pick(c.field, value),
    ),
  ),
  ChoiceFieldKind(:final options) => GcwChoice<String>(
    key: ValueKey('field:${c.field.id}'),
    label: c.text(c.field.labelKey),
    options: [for (final o in options) (o.id, c.text(o.labelKey))],
    value: c.form.picked(c.field.id)! as String,
    onChanged: (id) => c.form.pick(c.field, id),
    errorText: c.errorText,
  ),
  MultiFieldKind(:final options) => _withError(
    c,
    GcwMultiSelectField(
      field: c.field,
      options: options,
      locale: c.locale,
      selected: c.form.picked(c.field.id)! as Set<String>,
      onChanged: (option, checked) {
        final selected = {...c.form.picked(c.field.id)! as Set<String>};
        checked ? selected.add(option) : selected.remove(option);
        c.form.pick(c.field, selected);
      },
    ),
  ),
  CoordinateFieldKind() => GcwCoordinateField(
    field: c.field,
    form: c.form,
    locale: c.locale,
    clipboard: c.clipboard,
    location: c.location,
    errorText: c.errorText,
  ),
  UnitFieldKind() => _dropdown(c, [
    for (final unit in c.form.unitsFor(c.field))
      (unit.key, '${c.text(unit.labelKey)} (${unit.symbol})'),
  ]),
  AlphabetFieldKind(:final custom) => _dropdown(c, [
    for (final alphabet in alphabets) (alphabet.key, c.text(alphabet.labelKey)),
    if (custom) (customAlphabet, c.text('letters.alphabet_custom')),
  ]),
  EllipsoidFieldKind() => GcwEllipsoidChoice(
    key: ValueKey('field:${c.field.id}'),
    locale: c.locale,
    value: '${c.form.picked(c.field.id)}',
    errorText: c.errorText,
    onChanged: (value) => c.form.pick(c.field, value),
  ),
  DateTimeFieldKind() => GcwDateTimeField(
    field: c.field,
    form: c.form,
    locale: c.locale,
    errorText: c.errorText,
  ),
  SeedFieldKind(:final long) => GcwSeedField(
    input: _textInput(
      c,
      type: long ? GcwInputType.text : GcwInputType.decimal,
      helper: c.text('seed.helper'),
    ),
    controller: c.form.textController(c.field.id),
    locale: c.locale,
    newSeed: long ? () => longSeed(c.newSeed) : () => '${c.newSeed()}',
  ),
  DisplayFieldKind() => GcwDisplayField(
    input: _textInput(c, helper: c.text('display.helper')),
    controller: c.form.textController(c.field.id),
    locale: c.locale,
    label: c.text(c.field.labelKey),
    display: c.displayInput,
  ),
  BoardFieldKind() => GcwBoardField(
    input: _textInput(
      c,
      singleLine: false,
      helper: c.text(c.boardInput?.helperKey ?? 'board.helper'),
    ),
    controller: c.form.textController(c.field.id),
    locale: c.locale,
    label: c.text(c.field.labelKey),
    board: c.boardInput,
  ),
  FileFieldKind() => GcwFileField(
    field: c.field,
    form: c.form,
    locale: c.locale,
    picker: c.filePicker,
    errorText: c.errorText,
  ),
};

/// Text- und Zahlenfelder über den UI-Kit-Baustein `GcwTextInput`
/// (Eingabeart, Einfügen/Löschen, eigenes Kontextmenü, UI-027).
Widget _textInput(
  FieldRenderContext c, {
  bool singleLine = true,
  GcwInputType type = GcwInputType.text,
  String? helper,
}) => GcwTextInput(
  key: ValueKey('field:${c.field.id}'),
  controller: c.form.textController(c.field.id),
  label: c.text(c.field.labelKey),
  locale: c.locale,
  clipboard: c.clipboard,
  inputType: type,
  singleLine: singleLine,
  helperText: helper,
  errorText: c.errorText,
);

Widget _withKeyPad(FieldRenderContext c, Widget input) => switch (c.keyPad) {
  null => input,
  final pad => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      input,
      const SizedBox(height: GcwMetrics.space8),
      GcwKeyPad(
        key: ValueKey('keypad:${c.field.id}'),
        pad: pad,
        controller: c.form.textController(c.field.id),
        locale: c.locale,
      ),
    ],
  ),
};

/// Eine Auswahlliste aus (Wert, Beschriftung)-Records.
Widget _dropdown(FieldRenderContext c, List<(String, String)> items) {
  final value = c.form.picked(c.field.id) as String?;
  return DropdownButtonFormField<String>(
    // Der Schlüssel enthält den Wert: Ändert ihn das Formular von außen
    // (z. B. Kategorie gewechselt), baut Flutter das Feld neu auf.
    key: ValueKey('field:${c.field.id}.$value'),
    isExpanded: true,
    initialValue: value,
    decoration: InputDecoration(
      labelText: c.text(c.field.labelKey),
      errorText: c.errorText,
    ),
    items: [
      for (final (id, label) in items)
        DropdownMenuItem(
          value: id,
          child: Text(label, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (selected) {
      if (selected != null) c.form.pick(c.field, selected);
    },
  );
}

/// Fehlertext unter Feldarten ohne eigenes `errorText` (Schalter, Segmente,
/// Mehrfachauswahl), damit jede Feldart den Feldfehler zeigt (UI-025).
/// Farbe aus dem Theme, nie fest (THM-3); zusätzlich Text, nicht nur Farbe (THM-17).
Widget _withError(FieldRenderContext c, Widget child) {
  final error = c.errorText;
  if (error == null) return child;
  return Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        child,
        Text(
          error,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.error),
        ),
      ],
    ),
  );
}
