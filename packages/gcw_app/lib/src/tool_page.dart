/// Eine Tool-Seite: Mitglieder-Auswahl (Familie) oder Formular, Ergebnis, Job.
///
/// Die Seite kennt **kein** einzelnes Tool. Sie liest die Beschreibung aus der
/// `ToolDefinition` und setzt drei Bausteine zusammen (SRP):
///
/// | Baustein        | Datei                    | Aufgabe                        |
/// |-----------------|--------------------------|--------------------------------|
/// | `ToolForm`      | `tool_form.dart`         | Eingabewerte, Startwerte       |
/// | `buildField`    | `fields/field_renderer`  | ein Widget je Feldart          |
/// | `ToolSession`   | `gcw_core` (je Tab)      | Lauf, Betriebsart, Abbruch     |
/// | `GcwRunArea`    | `run_area.dart`          | Fortschritt, Ergebnis, Knopf   |
///
/// Neue Tools, Folgen, Formate oder Einheiten brauchen deshalb keinen neuen
/// Screen (T1, U1).
///
/// Flutter-Begriffe für Einsteiger:
/// - `StatefulWidget` + `State`: Das Widget ist die (unveränderliche)
///   Beschreibung, der `State` lebt so lange wie die Seite im Baum steht.
/// - `initState`/`dispose`: einmal beim Einhängen bzw. Aushängen. Alles, was
///   in `initState` entsteht (Controller, Listener), wird in `dispose` frei.
/// - `setState(() {...})`: „mein Zustand hat sich geändert, bitte neu bauen“.
/// - `mounted`: `false`, sobald die Seite aus dem Baum entfernt wurde. Nach
///   einem `await` immer prüfen, bevor man `setState` aufruft.
/// - `WidgetsBindingObserver`: bekommt App-Ereignisse wie „App geht in den
///   Hintergrund“ (`didChangeAppLifecycleState`) – dann wird gespeichert.
/// - `LayoutBuilder`: liefert die echte verfügbare Breite; daraus entscheidet
///   die Seite ein- oder zweispaltig (eine GUI für alle Größen, U1).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'result_opener.dart';
import 'tokens.dart';

import 'app_scope.dart';
import 'fields/field_renderer.dart';
import 'frame_data.dart' show lengthUnits;
import 'history.dart';
import 'l10n.dart';
import 'ui_kit/gcw_choice.dart';
import 'ui_kit/gcw_map.dart';
import 'member_list.dart';
import 'result_map.dart';
import 'run_area.dart';
import 'result_view.dart';
import 'run_session.dart';
import 'deeplink.dart';
import 'saved_inputs.dart';
import 'services.dart';
import 'share_dialog.dart';
import 'tool_data.dart';
import 'tool_form.dart';
import 'tool_info_sheet.dart';
import 'tool_list_texts.dart';
import 'views/custom_views.dart';
import 'views/symbol_table_library.dart';
import 'views/symbol_table_view.dart';
import 'views/tool_view.dart';

class ToolPage extends StatefulWidget {
  const ToolPage({
    super.key,
    required this.entry,
    required this.services,
    this.initialValues = const {},
    this.defaultCoordinateFormat,
    this.defaultLengthUnit,
    this.defaultEllipsoid,
    this.onSaved,
    this.onDuplicate,
    this.onSnapshot,
    this.session,
    this.active = true,
    this.onResult,
    this.onOpenTool,
    this.files,
    this.memberTexts = const RowTexts(descriptionLines: 2),
  });

  /// Was die Mitgliederauswahl einer Familie außer dem Namen zeigt.
  final RowTexts memberTexts;

  /// Dateispeicher des Tabs (`TabSnapshot.assets`, NAV-029). Ohne Angabe
  /// (Einzeltest) hat die Seite einen eigenen.
  final AssetStore? files;

  /// Meldet den `display` des letzten Ergebnisses für die Tab-Vorschau
  /// (ADR-0049 Nr. 4); `null` = es gibt keins mehr (Fehler, leere Eingabe).
  final void Function(String? display)? onResult;

  /// Öffnet ein anderes Tool als neue Ebene im selben Tab (NAV-023). Ohne
  /// Rückruf (Einzeltest) zeigt die Seite keine Aktionsknöpfe.
  final Future<void> Function(OpenToolAction action)? onOpenTool;

  final ToolEntry entry;
  final AppServices services;

  /// Lauf-Sitzung des Tabs (`TabsController.sessionFor`). Die Seite hört nur
  /// zu und entsorgt sie **nicht**: Ein Tab-Wechsel bricht keinen Lauf ab
  /// (RUN-016). Ohne Angabe (Einzeltest) besitzt die Seite eine eigene.
  final ToolSession? session;

  /// Wird die Seite gerade gezeigt? Versteckte Tabs (IndexedStack) rechnen beim
  /// Start nicht alle los; der erste Lauf kommt, wenn der Tab sichtbar wird.
  final bool active;

  /// Startwerte aus Tab, Verlauf oder Link (leer = neues Tool).
  final Map<String, Object?> initialValues;

  /// Standard-Koordinatenformat aus den Einstellungen (D2.1).
  final CoordinateFormatInfo? defaultCoordinateFormat;

  /// Einheit leerer Längenfelder (`ToolForm`).
  final String? defaultLengthUnit;

  /// Ellipsoid aus den Einstellungen.
  final String? defaultEllipsoid;

  /// Nach dem Verlassen mit Inhalt: Verlaufseintrag speichern.
  final Future<void> Function(HistoryEntry entry)? onSaved;

  /// „In neuen Tab kopieren“: dasselbe Tool mit diesen Werten (U3).
  final void Function(Map<String, Object?> values)? onDuplicate;

  /// Meldet den aktuellen Stand (Tab-Persistenz, STATE-012).
  final void Function(Map<String, Object?> values)? onSnapshot;

  @override
  State<ToolPage> createState() => _ToolPageState();
}

class _ToolPageState extends State<ToolPage> with WidgetsBindingObserver {
  late final ToolForm _form;
  late final ToolSession _session;
  late final bool _ownsSession;
  StreamSubscription<RunState>? _runSub;

  /// Phase des letzten Ereignisses: `idle` meldet nur nach einem Lauf (nicht
  /// beim Start, sonst löschte ein frisch geöffneter Tab seine Vorschau).
  RunPhase _lastPhase = RunPhase.idle;

  /// Tool→Tool-Aktionen zum aktuellen Ergebnis (NAV-023).
  List<OpenToolAction> _openActions = const [];

  /// Entprellt Tab-Snapshots: nicht bei jedem Tastendruck schreiben.
  Timer? _snapshotTimer;

  /// Verhindert doppeltes Speichern (Pause + Dispose).
  bool _savedOnLeave = false;

  /// Die eigene View des Tools wird gerade geladen (NAV-034).
  bool _viewLoading = false;

  ToolDefinition get _definition => widget.entry.definition;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _form = ToolForm(
      _definition,
      initial: widget.initialValues,
      defaultCoordinateFormat: widget.defaultCoordinateFormat,
      defaultLengthUnit: widget.defaultLengthUnit,
      defaultEllipsoid: widget.defaultEllipsoid,
      files: widget.files,
    )..addListener(_onFormChanged);
    _ownsSession = widget.session == null;
    _session =
        widget.session ?? createToolSession(widget.services, widget.entry);
    // Erst den Stand lesen, dann zuhören (RUN-016): ein laufender oder
    // fertiger Lauf des Tabs ist beim Wiederanzeigen sofort da.
    final now = _session.controller.state;
    _lastPhase = now.phase;
    if (now.phase == RunPhase.done && now.output != null) {
      final display = now.output!.display;
      _openActions = _actionsFor(now.output!);
      // Wieder angezeigter Tab (Wechsel, Zurück aus dem Stapel): die Vorschau
      // gehört zu diesem Ergebnis. Erst nach dem Bauen melden (kein
      // `notifyListeners` im Build).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onResult?.call(display);
      });
    }
    _runSub = _session.controller.states.listen(_onRunState);
    _loadView();
    _startInitialRun();
  }

  /// Lädt die eigene View des Tools beim Öffnen (NAV-034, Lazy Loading). Bis
  /// sie da ist, zeigt eine eigene Eingabe einen Platzhalter; schlägt das
  /// Laden fehl, bleibt das Standardformular und der Fehler geht an den
  /// globalen Fehlerabfang (Q1).
  Future<void> _loadView() async {
    if (!hasCustomView(_definition) || customViewFor(_definition) != null) {
      return;
    }
    _viewLoading = true;
    try {
      await ensureCustomView(_definition);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'gcw_app views',
          context: ErrorDescription(
            'beim Laden der View von ${_definition.id}',
          ),
        ),
      );
    }
    _viewLoading = false;
    _rebuild();
  }

  List<OpenToolAction> _actionsFor(ToolOutput output) =>
      widget.onOpenTool == null
      ? const []
      : widget.entry.openActionsFor(_form.values(), output, catalogs: catalogs);

  void _onRunState(RunState s) {
    switch (s.phase) {
      case RunPhase.done when s.output != null:
        widget.onResult?.call(s.output!.display);
        _openActions = _actionsFor(s.output!);
      case RunPhase.error:
        widget.onResult?.call(null);
        _openActions = const [];
      case RunPhase.idle when _lastPhase != RunPhase.idle:
        widget.onResult?.call(null);
        _openActions = const [];
      default:
        break;
    }
    _lastPhase = s.phase;
    _rebuild();
  }

  ResultOpener? get _opener => switch (widget.onOpenTool) {
    final open? => ResultOpener(_definition, widget.services, open),
    null => null,
  };

  ToolViewController _viewController() => ToolViewController(
    definition: _definition,
    form: _form,
    locale: AppScope.of(context).locale,
    clipboard: widget.services.clipboard,
    state: _session.controller.state,
    map: (
      surface: widget.services.mapSurface,
      openUrl: widget.services.openUrl,
    ),
    coordinateFormat: widget.defaultCoordinateFormat,
    ellipsoid:
        Ellipsoid.tryParse(widget.defaultEllipsoid ?? '') ?? Ellipsoid.wgs84,
    lengthUnit: lengthUnits.firstWhere(
      (unit) => unit.key == widget.defaultLengthUnit,
      orElse: () => lengthUnits.first,
    ),
    location: widget.services.location,
    filePicker: widget.services.filePicker,
    saveFile: widget.services.saveFile,
    data: ToolDataStore(widget.services.storage, _definition.id),
    symbolTables: SymbolTableLibrary(
      tools: widget.services.tools,
      loadTool: widget.services.loadTool,
      assets: widget.services.assets,
    ),
    onStart: _run,
    onCancel: _session.cancel,
    onOpenTool: widget.onOpenTool,
    opener: _opener,
  );

  Future<void> _openMap(MapScene scene) {
    final locale = AppScope.of(context).locale;
    final open = widget.onOpenTool;
    final keep = keepMapAction(
      _definition,
      scene,
      locale: locale,
      ellipsoid: _form.ellipsoid,
    );
    return showMapDialog(
      context,
      scene: scene,
      locale: locale,
      surface: widget.services.mapSurface,
      openUrl: widget.services.openUrl,
      format: widget.defaultCoordinateFormat,
      ellipsoid: _form.ellipsoid,
      onKeep: open == null || keep == null ? null : () => open(keep),
    );
  }

  Future<void> _share() => showShareDialog(
    context,
    link: buildToolLink(widget.entry.id, _form.values()),
    locale: AppScope.of(context).locale,
    clipboard: widget.services.clipboard,
    resultText: _session.controller.state.output?.copy,
  );

  @override
  void didUpdateWidget(ToolPage old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _startInitialRun();
  }

  /// Gibt es etwas zu rechnen? Textfelder leer → nein (kein Fehler beim
  /// Öffnen); Tools ohne Textfeld rechnen mit ihren Standardwerten.
  bool get _canRun =>
      _form.hasInput ||
      !_form.activeFields.any(
        (f) =>
            f.kind is TextFieldKind ||
            f.kind is DisplayFieldKind ||
            f.kind is BoardFieldKind ||
            f.kind is IntegerFieldKind ||
            f.kind is SeedFieldKind ||
            f.kind is DecimalFieldKind ||
            f.kind is CoordinateFieldKind ||
            f.kind is DateTimeFieldKind ||
            f.kind is FileFieldKind,
      );

  /// Frisch geöffnet (Link, Verlauf, Neustart): unter `auto` sofort rechnen,
  /// sofern die Sitzung noch nichts hat. Unter `manual` rechnet nur der Knopf.
  void _startInitialRun() {
    final fresh = _session.controller.state.phase == RunPhase.idle;
    if (widget.active &&
        fresh &&
        _session.mode == RunMode.auto &&
        _canRun &&
        !(_definition.body is FamilyBody && _form.member == null)) {
      _session.values = _form.values();
      _session.runNow();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _snapshotTimer?.cancel();
    unawaited(_saveOnLeave());
    unawaited(_runSub?.cancel());
    // Nur eine selbst gebaute Sitzung endet mit der Seite; die eines Tabs
    // gehört dem `TabsController` (RUN-017).
    if (_ownsSession) _session.dispose();
    _form
      ..removeListener(_onFormChanged)
      ..dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _onFormChanged() {
    final selectingMember =
        _definition.body is FamilyBody && _form.member == null;
    if (selectingMember || !_canRun) {
      _session.clear(); // leere Eingabe: kein Lauf, kein Fehler
    } else {
      // `auto`: entprellter Live-Lauf; `manual`: nur „veraltet“ (RUN-021/022).
      _session.inputChanged(_form.values());
    }
    _rebuild();
    _savedOnLeave = false;
    _snapshotTimer?.cancel();
    _snapshotTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) widget.onSnapshot?.call(_form.snapshot());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Beim Pausieren nur den Tab-Stand sichern – das System darf die App danach
    // beenden. Einen Verlaufseintrag gibt es bei Pause nicht (ui:ST-68).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _snapshotTimer?.cancel();
      widget.onSnapshot?.call(_form.snapshot());
    }
  }

  /// „Berechnen“ (nur unter `manual`).
  void _run() {
    _session.values = _form.values();
    _session.runNow();
  }

  void _selectMember(String? id) {
    _session.clear();
    _form.setMember(id);
    // Sofort melden: Der Stern im Rahmen gilt dem Mitglied (STATE-031).
    widget.onSnapshot?.call(_form.snapshot());
  }

  /// Speichert beim Verlassen, nicht nach jedem Lauf (STATE-015).
  Future<void> _saveOnLeave() async {
    if (_savedOnLeave) return;
    _savedOnLeave = true;
    // Tab-Stand immer melden, damit ein Neustart ihn hat.
    widget.onSnapshot?.call(_form.snapshot());

    final state = _session.controller.state;
    final output = state.output;
    final error = state.error;
    if (!_form.hasInput && output == null && error == null) return;
    final onSaved = widget.onSaved;
    if (onSaved == null) return;

    final text = output == null
        ? (error?.code ?? '-')
        : formatToolOutput(output);
    await onSaved(
      HistoryEntry(
        id: widget.services.newId(),
        toolId: stateIdOf(widget.entry.id, _form.values()),
        at: widget.services.now(),
        summary: text.length > 80 ? '${text.substring(0, 80)}…' : text,
        values: _form.snapshot(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final body = _definition.body;
    final showMembers = body is FamilyBody && _form.member == null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GcwMetrics.space16,
        GcwMetrics.space12,
        GcwMetrics.space16,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            title: toolTitle(locale, _definition, _form.member),
            onBack: body is FamilyBody && !showMembers
                ? () => _selectMember(null)
                : null,
            backLabel: tr(locale, 'back'),
            copyLabel: tr(locale, 'copy_tab'),
            // Verweise statt Bytes: der Rahmen kopiert die Dateien in den
            // Speicher des neuen Tabs (NAV-036).
            onCopy: () => widget.onDuplicate?.call(_form.snapshot()),
            shareLabel: tr(locale, 'share'),
            onShare: _share,
            infoLabel: tr(locale, 'tool_info.open'),
            onInfo: () => showToolInfo(
              context,
              tool: _definition,
              memberId: _form.member,
              locale: locale,
              openUrl: widget.services.openUrl,
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          Expanded(
            child: showMembers
                ? GcwMemberList(
                    locale: locale,
                    members: body.members,
                    onSelect: _selectMember,
                    texts: widget.memberTexts,
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final form = _buildForm(locale);
                      final result = GcwRunArea(
                        state: _session.controller.state,
                        mode: _session.mode,
                        stale: _session.stale,
                        switchedToManual: _session.switchedToManual,
                        onRun: _run,
                        onCancel: _session.cancel,
                        locale: locale,
                        clipboard: widget.services.clipboard,
                        saveFile: widget.services.saveFile,
                        coordinateFormat: widget.defaultCoordinateFormat,
                        ellipsoid: _form.ellipsoid,
                        onOpenMap: _openMap,
                        opener: _opener,
                        outputBuilder: _customOutput(context),
                        actions: [
                          for (final action in _openActions)
                            if (widget.services.toolById(action.toolId)
                                case final target?)
                              FilledButton.tonalIcon(
                                key: ValueKey('open_tool.${action.toolId}'),
                                onPressed: () =>
                                    widget.onOpenTool?.call(action),
                                icon: const Icon(Icons.open_in_new),
                                label: Text(
                                  tr(locale, 'open_tool_with').replaceAll(
                                    '{tool}',
                                    tr(locale, target.titleKey),
                                  ),
                                ),
                              ),
                        ],
                      );
                      // Ab 600 dp: Eingabe links, Ergebnis rechts (UI-Spec FW-114).
                      final wide = constraints.maxWidth >= 600;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          bottom: GcwMetrics.space24,
                        ),
                        // Eine Liste zum Nachschlagen hat keine Eingabe und
                        // bekommt die ganze Breite.
                        child: body.fields.isEmpty && !_definition.codec
                            ? result
                            : wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: form),
                                  const SizedBox(width: GcwMetrics.space16),
                                  Expanded(child: result),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  form,
                                  const SizedBox(height: GcwMetrics.space16),
                                  result,
                                ],
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// Eigene Ausgabe-View (`CustomKind.output`/`full`) oder `null` = Standard.
  Widget? Function(ToolOutput)? _customOutput(BuildContext context) {
    final body = _definition.body;
    if (body is! CustomBody || body.kind == CustomKind.input) return null;
    final view = customViewFor(_definition);
    if (view == null) return null;
    final controller = _viewController();
    return (output) => view.buildOutput(context, output, controller);
  }

  /// Platzhalter, solange die View-Datei geladen wird (nur Web braucht Zeit).
  Widget _viewPlaceholder(String locale) => Row(
    key: const ValueKey('view.loading'),
    children: [
      const SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      const SizedBox(width: GcwMetrics.space12),
      Expanded(child: Text(tr(locale, 'view_loading'))),
    ],
  );

  /// Trägt gespeicherte Werte ein. Was das Tool heute nicht mehr annimmt,
  /// entfällt.
  void _openSaved(Map<String, Object?> values) {
    final controller = _viewController();
    for (final field in _definition.body.fields) {
      final value = values[field.id];
      if (value == null) continue;
      final checked = validateValues(
        [field],
        {field.id: value},
        catalogs: catalogs,
      );
      if (checked is Ok) controller.setValue(field.id, value);
    }
  }

  Widget _buildForm(String locale) {
    // Welches Feld hat der Kern beanstandet? Nur dieses wird markiert.
    final runError = _session.controller.state.error;
    final errorField = runError?.fields['field'];
    final body = _definition.body;
    // Eigene Eingabe-View (`CustomKind.input`/`full`); fehlt sie: Standard.
    final ownInput = body is CustomBody && body.kind != CustomKind.output;
    final custom = !ownInput
        ? null
        : _viewLoading
        ? _viewPlaceholder(locale)
        : customViewFor(_definition)?.build(context, _viewController());
    final labels = _definition.codecLabels;
    final cipher = labels == CodecLabels.cipher;
    final card = Card(
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child:
            custom ??
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encode/Decode kommt aus der Definition (T5), nicht aus dem Tool.
                if (_definition.codec) ...[
                  if (cipher)
                    SegmentedButton<String>(
                      key: const ValueKey('codec.mode'),
                      segments: [
                        ButtonSegment(
                          value: 'encode',
                          icon: const Icon(Icons.lock_outline),
                          label: Text(tr(locale, labels.encodeKey)),
                        ),
                        ButtonSegment(
                          value: 'decode',
                          icon: const Icon(Icons.lock_open),
                          label: Text(tr(locale, labels.decodeKey)),
                        ),
                      ],
                      selected: {_form.mode},
                      onSelectionChanged: (values) =>
                          _form.setMode(values.first),
                    )
                  else
                    GcwChoice<String>(
                      key: const ValueKey('codec.mode'),
                      label: tr(locale, 'codec.mode'),
                      showLabel: false,
                      options: [
                        ('encode', tr(locale, labels.encodeKey)),
                        ('decode', tr(locale, labels.decodeKey)),
                      ],
                      value: _form.mode,
                      onChanged: _form.setMode,
                    ),
                  const SizedBox(height: GcwMetrics.space12),
                ],
                for (final field in _form.visibleFields)
                  Padding(
                    padding: const EdgeInsets.only(bottom: GcwMetrics.space12),
                    child: buildField(
                      FieldRenderContext(
                        field: field,
                        form: _form,
                        locale: locale,
                        clipboard: widget.services.clipboard,
                        location: widget.services.location,
                        error: errorField == field.id ? runError : null,
                        filePicker: widget.services.filePicker,
                        newSeed: widget.services.newSeed,
                        keyPad: switch (widget.entry.tool) {
                          final HasKeyPad tool => tool.keyPad(
                            field.id,
                            _form.values(),
                          ),
                          _ => null,
                        },
                        codeSigns: switch (widget.entry.tool) {
                          final HasCodeSigns tool => tool.codeSigns(
                            field.id,
                            _form.values(),
                          ),
                          _ => null,
                        },
                        boardInput: switch (widget.entry.tool) {
                          final HasBoardInput tool => tool.boardInput(
                            _form.values(),
                          ),
                          _ => null,
                        },
                        displayInput: switch (widget.entry.tool) {
                          final HasDisplayInput tool => tool.displayInput(
                            _form.values(),
                          ),
                          _ => null,
                        },
                      ),
                    ),
                  ),
                if (_definition.savedInputs case final saved?)
                  SavedInputsBar(
                    saved: saved,
                    data: savedInputStore(
                      widget.services.storage,
                      _definition.id,
                      saved,
                    ),
                    values: _form.values(),
                    locale: locale,
                    onOpen: _openSaved,
                  ),
                // Knopf, Fortschritt und Abbrechen liegen in der `GcwRunArea`
                // (Ergebnisbereich, RUN-025); unter `auto` gibt es keinen Knopf.
              ],
            ),
      ),
    );
    if (body is! SymbolTableBody) return card;
    // Symboltabelle: Formular plus Tabelle und Symbolfolge (BODY-009/010).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        card,
        const SizedBox(height: GcwMetrics.space8),
        SymbolTableView(
          entry: widget.entry,
          body: body,
          assets: widget.services.assets,
          form: _form,
          locale: locale,
          onOpenTool: widget.onOpenTool,
        ),
      ],
    );
  }
}

/// Kopfzeile der Tool-Seite. Ein eigenes kleines Widget statt einer langen
/// `build`-Methode: flache Bäume sind leichter zu lesen und zu testen (U1).
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    required this.backLabel,
    required this.copyLabel,
    required this.onCopy,
    required this.shareLabel,
    required this.onShare,
    required this.infoLabel,
    required this.onInfo,
  });

  final String title;
  final VoidCallback? onBack;
  final String backLabel;
  final String copyLabel;
  final VoidCallback onCopy;
  final String shareLabel;
  final VoidCallback onShare;
  final String infoLabel;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (onBack != null)
        IconButton(
          tooltip: backLabel,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
      Expanded(
        // Der Titel öffnet die Info zum Tool (ui:APP-109).
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Tooltip(
            message: infoLabel,
            child: InkWell(
              key: const ValueKey('tool_info'),
              borderRadius: BorderRadius.circular(GcwMetrics.space8),
              onTap: onInfo,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const Icon(Icons.expand_more),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      IconButton(
        key: const ValueKey('share'),
        tooltip: shareLabel,
        onPressed: onShare,
        icon: const Icon(Icons.share),
      ),
      IconButton(
        key: const ValueKey('copy_tab'),
        tooltip: copyLabel,
        onPressed: onCopy,
        icon: const Icon(Icons.content_copy),
      ),
    ],
  );
}
