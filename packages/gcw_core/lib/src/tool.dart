/// Der Tool-Vertrag: Definition (Daten), Tool (Verhalten), Eintrag (Aufruf).
/// (TOOL-001–042, ADR-0003, ADR-0028, ADR-0033, ADR-0039, ADR-0042)
///
/// Überblick für Einsteiger:
///
/// | Baustein          | Wo                 | Was er enthält                        |
/// |-------------------|--------------------|---------------------------------------|
/// | `ToolDefinition`  | `definition.dart`  | nur Daten: ID, Titel, Felder, Gruppen |
/// | `CalcTool<M>` …   | `run.dart`         | `create` (Modell bauen) + Rechnen     |
/// | `ToolEntry`       | generiert          | prüft Werte, ruft das Tool auf        |
///
/// Es gibt **zwei Arten** von Tools. Die Art ist ein Typ, kein Schalter:
/// - `CalcTool`: rechnet und liefert ein `Result` (Division, Flaggen, Zähler).
/// - `CodecTool`: hat zwei Richtungen `encode`/`decode` (ROT-13, Base64).
///
/// „Lang laufend“ ist **keine** Art (RUN-002, ADR-0044): Jedes Tool hat denselben
/// Lauf-Vertrag (`RunContext`). Ein langsames Tool ruft in `run` einfach
/// `await ctx.checkpoint()` und meldet Fortschritt; Signatur und Definition
/// bleiben gleich. Der Rahmen (`RunController`) entscheidet, wann er Fortschritt
/// zeigt.
///
/// Warum `sealed`? `ToolEntry.runValues` macht einen `switch` über die Art. Der
/// Compiler prüft, dass jede Art behandelt ist. Ein Tool kann nicht „ein
/// bisschen Codec“ sein – genau das verlangt T5 („sauber unterscheidbar“).
library;

import 'dart:async';

import 'fields.dart';
import 'licenses.dart';
import 'navigation.dart';
import 'output.dart';
import 'result.dart';
import 'run_contract.dart';

// `RunMode` und die Quellenangaben gehören zur Definition; `definition.dart` darf
// nur `tool.dart` importieren (ADR-0026), deshalb reicht diese Datei sie durch.
export 'licenses.dart';
export 'run_contract.dart' show RunMode;

/// Ob ein Tool im REST-Server erreichbar ist (ADR-0030).
enum ServerExposure { exposed, omitted }

/// Datenbeschreibung der Oberfläche. Die App zeichnet daraus die Seite; das
/// Tool selbst enthält keine Widgets (U1, UI-008).
sealed class ToolBody {
  const ToolBody();

  /// Die Eingabefelder, egal welche Variante.
  List<FieldSpec> get fields;
}

/// Regelfall: Felder untereinander, darunter das Ergebnis.
final class FormBody extends ToolBody {
  @override
  final List<FieldSpec> fields;
  const FormBody(this.fields);
}

/// Familie: erst ein Mitglied wählen, dann dieselben Felder für alle.
final class FamilyBody extends ToolBody {
  final List<Choice> members;
  @override
  final List<FieldSpec> fields;
  const FamilyBody(this.members, this.fields);
}

/// Wer zeichnet die Eingabe und die Ausgabe? (ADR-0047 Nr. 2)
///
/// | Art      | eigene Eingabe | eigene Ausgabe |
/// |----------|----------------|----------------|
/// | `input`  | ja             | nein           |
/// | `output` | nein           | ja             |
/// | `full`   | ja             | ja             |
enum CustomKind { input, output, full }

/// Eigene View in der App (BODY-xxx, ADR-0047). Die **Definition bleibt Daten**:
/// Sie nennt nur die Art und die Standard-Felder (damit Tabs, Verlauf, Link,
/// Server und Prüfung unverändert funktionieren). Die View selbst steht in der
/// App und wird über die Tool-ID gefunden; fehlt sie, zeigt die App das
/// Standardformular (kein Absturz).
final class CustomBody extends ToolBody {
  final CustomKind kind;
  @override
  final List<FieldSpec> fields;
  const CustomBody(this.kind, this.fields);
}

/// Symboltabelle als **Daten** (ADR-0047 Nr. 6): Tabelle (Bild-ZIP oder JSON im
/// Tool-Ordner), Konfiguration und die Standard-Felder. Sonderfälle (eigene
/// Sortierung, eigene Verschlüsselung) liefert das Tool als `SymbolTableHooks`
/// (`HasSymbolHooks`, `hooks.dart` im Tool-Ordner), nie die Definition.
///
/// `config` hat bei einem Bild-ZIP die Schlüssel aus `config.file`
/// (`SymbolTableConfig`). Bei JSON sind es `case_sensitive` (bool, Standard
/// `false`) und `ignore` (String: Zeichen, die beim Verschlüsseln übersprungen
/// werden).
final class SymbolTableBody extends ToolBody {
  /// Asset-Pfad der Tabelle, relativ zur Wurzel von `gcw_core`: ein Bild-ZIP
  /// (`.zip`) oder eine JSON-Liste.
  final String tablePath;
  final Map<String, Object?> config;
  @override
  final List<FieldSpec> fields;
  const SymbolTableBody({
    required this.tablePath,
    required this.fields,
    this.config = const {},
  });
}

/// Eine frühere ID eines Tools. [values] sind die Eingaben, für die sie stand:
/// `fibonacci_numbersequence_nth` war ein eigenes Tool und ist heute die Familie
/// `number_sequences` mit `member: fibonacci` und `query: nth`.
final class ToolAlias {
  final String id;
  final Map<String, Object?> values;
  const ToolAlias(this.id, [this.values = const {}]);
}

/// Eingaben, die sich unter einem Namen speichern lassen (STATE-008): Liegt in
/// der Definition, die App zeigt dann „Speichern“ und „Gespeicherte“ unter dem
/// Formular. Die Sätze sind Nutzerdaten und gehören zu keinem Tab.
final class SavedInputs {
  /// IDs der Felder, die ein Satz enthält. Ohne Wert im ersten Feld gibt es
  /// nichts zu speichern.
  final List<String> fields;

  /// Werte, die beim Öffnen zusätzlich gelten, zum Beispiel die Auswahl
  /// „Eigenes Alphabet“.
  final Map<String, Object?> onOpen;

  /// Art der geteilten Nutzerdaten (STATE-029), `null` = nur dieses Tool.
  final String? shared;

  const SavedInputs(this.fields, {this.onOpen = const {}, this.shared});
}

/// Metadaten eines Tools. **Nur Daten**, keine Funktionen: Diese Klasse wird
/// beim App-Start für Liste und Suche geladen, das Tool-Modul erst beim Öffnen
/// (TOOL-002, TOOL-023, P4).
final class ToolDefinition {
  /// Stabile ID (snake_case). Steht in Links, Verlauf, Tabs und REST.
  final String id;

  /// Frühere IDs, die weiter zu diesem Tool führen (TOOL-003): alte Link-IDs
  /// und `longId` (`Klasse_id`), unter der die alte App Favoriten speichert.
  final List<ToolAlias> aliases;

  /// Statischer Textschlüssel des Titels, nie `'tool.' + id` (L10N-002).
  final String titleKey;

  /// Textschlüssel `<id>.description` und `<id>.example` für die Toollisten;
  /// `null` = das Tool hat keinen solchen Text (TOOL-002, ui:APP-97).
  final String? descriptionKey;
  final String? exampleKey;
  final String category;
  final ToolBody body;

  /// `true` = Codec-Tool: Die UI zeigt den Umschalter, der Schlüssel `mode`
  /// ist erlaubt. Muss zur Tool-Art passen (TOOL-030; geprüft in `rot13_test`).
  final bool codec;

  /// Wie der Umschalter die Richtungen nennt.
  final CodecLabels codecLabels;

  /// Betriebsart des Rahmens (RUN-020): `auto` = live rechnen, `manual` =
  /// Button + „veraltet“. `manual` ist ein Hinweis auf ein bekanntes langsames
  /// Tool, **keine** Tool-Art; unter `auto` schaltet die Sitzung selbst um.
  final RunMode runMode;
  final ServerExposure server;

  /// Suchbegriffe (Textschlüssel oder Wörter), beim Tool statt zentral.
  final List<String> keywords;

  /// Auswahlgruppen, in denen das Tool erscheint (TOOL-012).
  final List<String> groups;

  /// Position in Gruppen (kleiner = weiter vorn); gleiche Werte nach `id` (T3).
  /// Ein Wert unter 0 heftet das Tool in seiner Kategorie oben an, vor A–Z.
  final int order;

  /// Tool-IDs, die dieses Tool per `OpenToolAction` öffnen darf (NAV-023,
  /// TOOL-051). Statisch; der Generator weist unbekannte IDs ab.
  final List<String> opensTools;

  /// Höchste Laufzeit eines Laufs; `null` = [defaultTimeLimit], 30 s (RUN-019).
  final Duration? timeLimit;

  /// Quellen und Lizenzen in Anzeigereihenfolge (TOOL-017).
  final List<ToolLicense> licenses;

  /// Eingaben mit Namen speichern; `null` = das Tool bietet es nicht an.
  final SavedInputs? savedInputs;

  const ToolDefinition({
    required this.id,
    this.aliases = const [],
    required this.titleKey,
    this.descriptionKey,
    this.exampleKey,
    required this.category,
    required this.body,
    this.codec = false,
    this.codecLabels = CodecLabels.cipher,
    this.runMode = RunMode.auto,
    this.server = ServerExposure.exposed,
    this.keywords = const [],
    this.groups = const [],
    this.order = 0,
    this.opensTools = const [],
    this.timeLimit,
    this.licenses = const [],
    this.savedInputs,
  });

  /// Alle Schlüssel, die dieses Tool annimmt (TOOL-041) – abgeleitet, nie gepflegt.
  Set<String> get acceptedKeys {
    final fields = body.fields;
    return {
      for (final field in fields) field.id,
      if (body is FamilyBody) memberKey,
      if (codec) modeKey,
      ...allCoordinateKeys(fields),
    };
  }
}

/// Beschriftung der beiden Richtungen eines Codec-Tools als Textschlüssel.
/// Nicht jedes verschlüsselt: Ein QR-Code wird erzeugt und gelesen, ein Programm
/// ausgeführt. Neue Paare kommen hier dazu, damit gleiche Tools gleich heißen.
final class CodecLabels {
  final String encodeKey;
  final String decodeKey;
  const CodecLabels._(this.encodeKey, this.decodeKey);

  /// Verschlüsseln und Entschlüsseln.
  static const cipher = CodecLabels._('codec.encode', 'codec.decode');
  static const program = CodecLabels._(
    'codec.program_encode',
    'codec.program_decode',
  );
  static const read = CodecLabels._('codec.read_encode', 'codec.read_decode');
  static const solve = CodecLabels._(
    'codec.solve_encode',
    'codec.solve_decode',
  );
  static const split = CodecLabels._(
    'codec.split_encode',
    'codec.split_decode',
  );
  static const simulate = CodecLabels._(
    'codec.simulate_encode',
    'codec.simulate_decode',
  );
  static const hide = CodecLabels._('codec.hide_encode', 'codec.hide_decode');
  static const obfuscate = CodecLabels._(
    'codec.obfuscate_encode',
    'codec.obfuscate_decode',
  );
  static const hash = CodecLabels._('codec.hash_encode', 'codec.hash_decode');
  static const steps = CodecLabels._(
    'codec.steps_encode',
    'codec.steps_decode',
  );
  static const signs = CodecLabels._(
    'codec.signs_encode',
    'codec.signs_decode',
  );
  static const letters = CodecLabels._(
    'codec.letters_encode',
    'codec.letters_decode',
  );
  static const values = CodecLabels._(
    'codec.values_encode',
    'codec.values_decode',
  );
  static const codes = CodecLabels._(
    'codec.codes_encode',
    'codec.codes_decode',
  );
  static const words = CodecLabels._(
    'codec.words_encode',
    'codec.words_decode',
  );
  static const roman = CodecLabels._(
    'codec.roman_encode',
    'codec.roman_decode',
  );
  static const elements = CodecLabels._(
    'codec.elements_encode',
    'codec.elements_decode',
  );
  static const binary = CodecLabels._(
    'codec.binary_encode',
    'codec.binary_decode',
  );
  static const hex = CodecLabels._('codec.hex_encode', 'codec.hex_decode');
  static const bits = CodecLabels._('codec.bits_encode', 'codec.bits_decode');
  static const date = CodecLabels._('codec.date_encode', 'codec.date_decode');
  static const day = CodecLabels._('codec.day_encode', 'codec.day_decode');
  static const week = CodecLabels._('codec.week_encode', 'codec.week_decode');
  static const picture = CodecLabels._(
    'codec.picture_encode',
    'codec.picture_decode',
  );
}

/// Basis aller Tools. `M` ist das Modell, das `create` aus geprüften Werten baut.
sealed class Tool<M> {
  const Tool();

  ToolDefinition get definition;

  /// Baut das Modell aus **bereits geprüften** Werten. Hier steht keine
  /// Typprüfung mehr – die hat der Kern erledigt (ADR-0042).
  M create(FieldValues values);

  /// Eigene Tab-Vorschau (TOOL-052, NAV-031 b); `null` = Standard. Reiner
  /// Text aus dem Modell, startet nie einen Lauf.
  TabPreview? preview(M model) => null;

  /// Angebotene Tool→Tool-Aktionen zu einer Ausgabe (NAV-023). Ziele MÜSSEN
  /// in `definition.opensTools` stehen.
  List<OpenToolAction> openActions(M model, ToolOutput output) => const [];
}

/// Rechen-Tool: eine Berechnung, ein Ergebnis. Darf asynchron sein
/// (`FutureOr`), z. B. um ein Asset zu laden oder mit `ctx.checkpoint()` und
/// `ctx.progress(...)` lange zu rechnen (RUN-001, RUN-008).
abstract class CalcTool<M> extends Tool<M> {
  const CalcTool();

  FutureOr<Result<ToolOutput>> run(M model, RunContext ctx);
}

/// Encode/Decode-Tool: zwei reine Funktionen. Welche läuft, entscheidet der
/// Kern anhand des Schlüssels `mode` – das Tool sieht die Richtung nie (T5).
///
/// Beide Richtungen haben denselben Lauf-Vertrag wie `CalcTool.run`
/// (ADR-0044): `FutureOr` und `ctx`. So kann auch nur eine Richtung lange
/// laufen (z. B. Hash knacken), ohne dass sich die Tool-Art ändert.
abstract class CodecTool<M> extends Tool<M> {
  const CodecTool();

  FutureOr<Result<ToolOutput>> encode(M model, RunContext ctx);
  FutureOr<Result<ToolOutput>> decode(M model, RunContext ctx);
}

/// Eintrag in der Registry: ein typgelöschter Adapter um ein Tool.
///
/// *Typgelöscht* (type erasure) heißt: Die Registry ist eine `List<ToolEntry>`,
/// obwohl jedes Tool ein anderes Modell `M` hat. App und Server rufen nur
/// `runValues` auf und müssen den Modelltyp nie kennen.
final class ToolEntry {
  final Tool<Object?> tool;
  const ToolEntry(this.tool);

  ToolDefinition get definition => tool.definition;
  String get id => definition.id;

  /// Wirksames Zeitlimit eines Laufs (RUN-019).
  Duration get timeLimit => definition.timeLimit ?? defaultTimeLimit;

  /// Tab-Vorschau aus einem Snapshot (NAV-031): `Tool.preview` → Standard.
  /// Reine Funktion, startet **nie** einen Lauf. `title` kommt übersetzt von
  /// der App; `resultDisplay` ist der mitgespeicherte `display` des letzten
  /// Ergebnisses (ADR-0049 Nr. 4). Ungültige Werte ergeben die Standardvorschau.
  TabPreview previewFor(
    Map<String, Object?> values, {
    required String title,
    String? icon,
    String? resultDisplay,
    Catalogs catalogs = const Catalogs(),
  }) {
    final body = definition.body;
    final checked = validateValues(
      body.fields,
      values,
      members: body is FamilyBody ? [for (final m in body.members) m.id] : null,
      codec: definition.codec,
      catalogs: catalogs,
    );
    if (checked case Ok(:final value)) {
      try {
        final own = tool.preview(tool.create(value));
        if (own != null) return own;
      } on Object {
        // Eine kaputte Vorschau darf das Sheet nie stören: Standard.
      }
    }
    String? firstText;
    for (final field in body.fields) {
      final raw = values[field.id];
      if (field.kind is TextFieldKind &&
          raw is String &&
          raw.trim().isNotEmpty) {
        firstText = raw;
        break;
      }
    }
    return defaultPreview(
      title: title,
      icon: icon,
      firstText: firstText,
      resultDisplay: resultDisplay,
    );
  }

  /// Tool→Tool-Aktionen zu einem Ergebnis (NAV-023). Reine Funktion: prüft die
  /// Werte, baut das Modell und fragt `Tool.openActions`. Ungültige Werte oder
  /// ein Fehler im Tool ergeben **keine** Aktionen (nie ein Absturz der Seite).
  /// Ziele, die nicht in `opensTools` stehen, werden verworfen (TOOL-051).
  List<OpenToolAction> openActionsFor(
    Map<String, Object?> values,
    ToolOutput output, {
    Catalogs catalogs = const Catalogs(),
  }) {
    final body = definition.body;
    final checked = validateValues(
      body.fields,
      values,
      members: body is FamilyBody ? [for (final m in body.members) m.id] : null,
      codec: definition.codec,
      catalogs: catalogs,
    );
    if (checked case Ok(:final value)) {
      try {
        return [
          for (final a in tool.openActions(tool.create(value), output))
            if (definition.opensTools.contains(a.toolId)) a,
        ];
      } on Object {
        return const [];
      }
    }
    return const [];
  }

  /// **Einziger** Einstieg für App und Server: prüfen, Modell bauen, ausführen.
  ///
  /// Der Strom endet mit genau **einem** `RunDone` oder `RunError` (RUN-005).
  /// Fortschritt meldet das Tool über `ctx` (Weg: `onEvent` des Hosts), nicht
  /// über diesen Strom. Nach einem Abbruch (`RunCancelled`) endet der Strom
  /// ohne Ereignis: Abbruch ist kein Fehler (RUN-015). Jeder andere
  /// unerwartete Fehler wird zu `RunError(error_internal)` mit `cause`
  /// (RUN-018); `error_internal` verrät dem Client nichts (ERR-013).
  Stream<RunEvent> runValues(
    Map<String, Object?> values,
    RunContext ctx,
  ) async* {
    final body = definition.body;
    final checked = validateValues(
      body.fields,
      values,
      members: body is FamilyBody ? [for (final m in body.members) m.id] : null,
      codec: definition.codec,
      catalogs: ctx.catalogs,
    );
    final FieldValues valid;
    switch (checked) {
      case Err(:final error):
        yield RunError(error);
        return;
      case Ok(:final value):
        valid = value;
    }
    final Result<ToolOutput> result;
    try {
      final model = tool.create(valid);
      result = switch (tool) {
        CalcTool<Object?> t => await t.run(model, ctx),
        CodecTool<Object?> t =>
          await (valid.mode == 'decode'
              ? t.decode(model, ctx)
              : t.encode(model, ctx)),
      };
    } on RunCancelled {
      return;
    } on Object catch (cause, stack) {
      yield RunError(
        const AppException('error_internal', kind: ErrorKind.internal),
        cause: cause,
        stack: stack,
      );
      return;
    }
    switch (result) {
      case Ok(:final value):
        yield RunDone(value);
      case Err(:final error):
        yield RunError(error);
    }
  }
}

/// Ein Tool mit dieser ID gibt es nicht (alter Tab, veralteter Link).
/// Eigener Typ statt `StateError`: `Error` heißt Programmierfehler (TOOL-042).
final class UnknownToolException implements Exception {
  final String id;
  const UnknownToolException(this.id);

  @override
  String toString() => 'UnknownToolException($id)';
}
