/// Lauf-Vertrag: ein `run` für jedes Tool (ADR-0044, RUN-001…024).
///
/// Es gibt **keine** Tool-Art „lang laufend“. Jedes Tool rechnet mit
/// `run(model, ctx)`; ob es schnell oder langsam ist, entscheidet der Rahmen
/// zur Laufzeit. Dieser Kern-Teil ist flutterfrei (RUN-011) und läuft auf VM,
/// Web und Server gleich.
///
/// Bausteine:
///
/// | Baustein           | Aufgabe                                              |
/// |--------------------|------------------------------------------------------|
/// | `RunEvent`         | was ein Lauf meldet: Fortschritt, Teilergebnis, Ende |
/// | `RunContext`       | was ein Tool vom Host bekommt: Fortschritt, Haltepunkt |
/// | `RunController`    | führt **einen** Lauf je Tab aus, Zustand, Abbruch     |
/// | `shouldSwitchToManual` | reine Entscheidung „zu langsam für live“         |
/// | `ToolSession`      | Tab-Sitzung: Entprellung, Modus, `stale`              |
///
/// Sprachhinweis: `FutureOr<T>` ist „entweder ein `T` oder ein `Future<T>`“.
/// So darf ein Tool synchron zurückgeben und trotzdem später `async` werden,
/// ohne dass sich die Signatur ändert.
library;

import 'dart:async';

import 'assets.dart';
import 'fields.dart' show Catalogs;
import 'output.dart';
import 'result.dart';

// ---------------------------------------------------------------- Konstanten
// Startwerte, **nicht kalibriert** (ANNAHME A-27). Ein Rechner, kein Gerätemix.

/// Entprellung der Eingabe unter `auto` (RUN-021).
const Duration liveDebounce = Duration(milliseconds: 250);

/// Ab dieser Laufzeit zeigt der Rahmen Fortschritt und „Abbrechen“ (RUN-013).
const Duration runVisibleAfter = Duration(milliseconds: 500);

/// Ein Lauf gilt als „langsam“, wenn er mindestens so lange dauert (RUN-023).
const Duration slowRunThreshold = Duration(milliseconds: 500);

/// Ein einzelner Lauf ab dieser Dauer schaltet sofort auf manuell (RUN-023).
const Duration slowRunHardLimit = Duration(seconds: 2);

/// So viele langsame Läufe in Folge schalten auf manuell (RUN-023).
const int slowRunCount = 2;

/// `checkpoint()` gibt dem Event-Loop nach so viel Arbeit Luft (RUN-007).
const Duration checkpointSlice = Duration(milliseconds: 8);

/// Höchste Laufzeit eines Laufs, sofern `ToolDefinition.timeLimit` nichts
/// anderes setzt (RUN-019). Danach endet der Lauf mit `limit`/`time`; das Tool
/// hält an der nächsten `checkpoint()`-Stelle (Rechengrenze, Q-27).
const Duration defaultTimeLimit = Duration(seconds: 30);

// ---------------------------------------------------------------- Ereignisse

/// Was ein Lauf meldet. `sealed` = feste Variantenliste (RUN-003).
sealed class RunEvent {
  const RunEvent();
}

/// Fortschritt. `total == null` heißt unbestimmt (RUN-004). Ein Prozentwert
/// ist absichtlich nicht vorgesehen: Die UI rechnet `done / total`.
final class RunProgress extends RunEvent {
  final int done;
  final int? total;
  const RunProgress(this.done, {this.total});

  bool get isIndeterminate => total == null;
}

/// Teilergebnis, das schon vor dem Ende angezeigt werden darf.
final class RunPartial extends RunEvent {
  final ToolOutput output;
  const RunPartial(this.output);
}

/// Normales Ende mit Ergebnis.
final class RunDone extends RunEvent {
  final ToolOutput output;
  const RunDone(this.output);
}

/// Ende mit Fehler. Abbruch ist **kein** Fehler (ERR-018, RUN-015).
///
/// `cause`/`stack` sind nur bei unerwarteten Fehlern gesetzt (RUN-018); der
/// Rahmen reicht sie an den `ErrorCenter` weiter, sie gehen nie ins JSON.
final class RunError extends RunEvent {
  final AppException error;
  final Object? cause;
  final StackTrace? stack;
  const RunError(this.error, {this.cause, this.stack});
}

/// Wird von `checkpoint()` nach einem Abbruch geworfen. Der Rahmen macht daraus
/// den Zustand `cancelled`, nie einen Fehler.
final class RunCancelled implements Exception {
  const RunCancelled();

  @override
  String toString() => 'RunCancelled';
}

// ------------------------------------------------------------------ Betriebsart

/// `auto`: live rechnen, 250 ms entprellt, kein Button.
/// `manual`: Button von Anfang an, Eingabeänderung markiert das Ergebnis als
/// veraltet (RUN-020). Ein Hinweis auf ein bekanntes langsames Tool, keine
/// Tool-Art.
enum RunMode { auto, manual }

/// Reine Entscheidung: Soll unter `auto` auf `manual` umgeschaltet werden?
///
/// `true`, wenn die letzten [slowRuns] Läufe in Folge ≥ [threshold] dauerten
/// **oder** der letzte Lauf ≥ [hardLimit] (RUN-023). Ein einzelner Ausreißer
/// (z. B. kalter JIT) schaltet unter [hardLimit] nicht um.
bool shouldSwitchToManual(
  List<Duration> lastDurations, {
  Duration threshold = slowRunThreshold,
  Duration hardLimit = slowRunHardLimit,
  int slowRuns = slowRunCount,
}) {
  if (lastDurations.isEmpty) return false;
  if (lastDurations.last >= hardLimit) return true;
  if (lastDurations.length < slowRuns) return false;
  return lastDurations
      .sublist(lastDurations.length - slowRuns)
      .every((d) => d >= threshold);
}

// ------------------------------------------------------------------ Kontext

/// Was ein Tool vom Host braucht – mehr nicht (RUN-006). Absichtlich **keine**
/// Locale, keine UI, kein Isolate, keine Uhr, kein Zufall (P2).
///
/// Ein Tool, das nichts davon nutzt, läuft unverändert. Ein langsames Tool ruft
/// in seiner äußeren Schleife `await ctx.checkpoint()` und meldet Fortschritt.
final class RunContext {
  RunContext({
    this.assets,
    this.catalogs = const Catalogs(),
    void Function(RunEvent event)? onEvent,
    this.slice = checkpointSlice,
  }) : _emit = onEvent;

  /// Asset-Quelle (Symboltabellen, große Daten); `null` = keine Assets.
  final AssetSource? assets;

  /// Kataloge der Erweiterungspunkte für die Feldprüfung (ARC-030).
  final Catalogs catalogs;

  /// Arbeitszeit zwischen zwei echten Yields in `checkpoint()`.
  final Duration slice;

  final void Function(RunEvent event)? _emit;
  final Stopwatch _sinceYield = Stopwatch()..start();
  bool _cancelled = false;

  /// `true`, sobald der Host abgebrochen hat.
  bool get isCancelled => _cancelled;

  /// Bestimmter Fortschritt: `done` von `total` Schritten.
  void progress(int done, int total) =>
      _emit?.call(RunProgress(done, total: total));

  /// Unbestimmter Fortschritt („läuft“, optional mit Schrittzahl).
  void progressIndeterminate([int done = 0]) => _emit?.call(RunProgress(done));

  /// Teilergebnis melden (RUN-006, RUN-031): Der Rahmen zeigt das **letzte**
  /// Teilergebnis, solange der Lauf sichtbar läuft. Es ist **kein**
  /// Endergebnis: Nach `RunDone` ersetzt es die Ausgabe, nach Abbruch, Fehler
  /// oder Zeitlimit verwirft die Oberfläche es (RUN-032). Ein Teilergebnis
  /// nach dem Ende des Laufs wird ignoriert.
  void partial(ToolOutput output) => _emit?.call(RunPartial(output));

  /// Kooperativer Haltepunkt (RUN-007): Alle [slice] gibt er dem Event-Loop
  /// Luft (Timer, Abbruch, im Web das Zeichnen) und wirft [RunCancelled], wenn
  /// abgebrochen wurde. Synchroner Code ohne `checkpoint()` ist **nicht**
  /// unterbrechbar (RUN-009).
  Future<void> checkpoint() async {
    if (_cancelled) throw const RunCancelled();
    if (_sinceYield.elapsed >= slice) {
      await Future<void>.delayed(Duration.zero);
      _sinceYield.reset();
      if (_cancelled) throw const RunCancelled();
    }
  }

  /// **Nur für den Host** (Controller, Server). Tools rufen das nie.
  /// Abweichung von RUN-006: die Liste nennt `cancel` nicht (siehe Übergabe 4a).
  void cancel() => _cancelled = true;
}

// --------------------------------------------------------------- Controller

/// `idle` nichts gelaufen · `running` < 500 ms (still) · `runningVisible`
/// ≥ 500 ms · `done` · `error` · `cancelled`. `stale` führt die [ToolSession].
enum RunPhase { idle, running, runningVisible, done, error, cancelled }

/// Momentaufnahme eines Laufs. Unveränderlich.
final class RunState {
  final RunPhase phase;
  final RunProgress? progress;
  final ToolOutput? partial;
  final ToolOutput? output;
  final AppException? error;

  const RunState(
    this.phase, {
    this.progress,
    this.partial,
    this.output,
    this.error,
  });

  bool get isRunning =>
      phase == RunPhase.running || phase == RunPhase.runningVisible;

  bool get isFinished =>
      phase == RunPhase.done ||
      phase == RunPhase.error ||
      phase == RunPhase.cancelled;

  RunState _copyWith({
    RunPhase? phase,
    RunProgress? progress,
    ToolOutput? partial,
  }) => RunState(
    phase ?? this.phase,
    progress: progress ?? this.progress,
    partial: partial ?? this.partial,
  );
}

/// Was ein Lauf sein darf: `Stream<RunEvent>`, `Future` oder ein direkter Wert
/// vom Typ `RunEvent`, `Result<ToolOutput>` oder `ToolOutput`.
typedef RunFunction = FutureOr<Object> Function(RunContext ctx);

/// Führt Läufe aus. **Gehört dem Tab, nicht dem Widget** (RUN-011/016): Wer
/// zuhört, ist egal; ein Tab-Wechsel bricht nichts ab. Nur der **neueste** Lauf
/// schreibt Zustand und Ergebnis (RUN-014).
class RunController {
  RunController({
    this.assets,
    this.catalogs = const Catalogs(),
    this.visibleAfter = runVisibleAfter,
    this.slice = checkpointSlice,
    this.timeLimit = defaultTimeLimit,
    DateTime Function()? now,
    this.onInternalError,
  }) : _now = now ?? DateTime.now;

  final AssetSource? assets;
  final Catalogs catalogs;
  final Duration visibleAfter;

  /// Standard-Zeitlimit je Lauf (RUN-019); [start] kann es je Tool überstimmen.
  final Duration timeLimit;

  /// Arbeitszeit zwischen zwei Yields in `ctx.checkpoint()` (RUN-007).
  final Duration slice;
  final DateTime Function() _now;

  /// Wird bei unerwarteten Fehlern gerufen (RUN-018); die App verbindet hier
  /// den `ErrorCenter`.
  final void Function(Object cause, StackTrace? stack)? onInternalError;

  final _states = StreamController<RunState>.broadcast();
  final List<Duration> _durations = [];
  RunState _state = const RunState(RunPhase.idle);
  int _runId = 0;
  Timer? _timer;
  Timer? _limitTimer;
  RunContext? _ctx;
  // ignore: cancel_subscriptions
  StreamSubscription<RunEvent>? _sub;
  DateTime? _started;
  bool _disposed = false;

  /// Aktueller Stand zum späten Anhängen (RUN-016): erst lesen, dann hören.
  RunState get state => _state;

  /// Zustandsänderungen (Broadcast; kein Zuhörer nötig, der Lauf geht weiter).
  Stream<RunState> get states => _states.stream;

  /// Laufzeiten der letzten Läufe (neueste zuletzt); Grundlage für
  /// [shouldSwitchToManual]. Ein abgelöster Lauf zählt mit seiner Laufzeit bis
  /// zum Ablösen als Untergrenze.
  List<Duration> get durations => List.unmodifiable(_durations);

  Duration get elapsed =>
      _started == null ? Duration.zero : _now().difference(_started!);

  /// Startet [fn]. Ein laufender Lauf wird abgebrochen (RUN-014). [limit]
  /// ersetzt [timeLimit] (z. B. `ToolDefinition.timeLimit`, RUN-019).
  void start(RunFunction fn, {Duration? limit}) {
    if (_disposed) return;
    if (_state.isRunning) _record();
    _teardown();
    final id = ++_runId;
    _started = _now();
    final ctx = RunContext(
      assets: assets,
      catalogs: catalogs,
      slice: slice,
      onEvent: (e) => _onEvent(id, e),
    );
    _ctx = ctx;
    _set(const RunState(RunPhase.running));
    _timer = Timer(visibleAfter, () {
      if (id == _runId && _state.phase == RunPhase.running) {
        _set(_state._copyWith(phase: RunPhase.runningVisible));
      }
    });
    // Zeitlimit (RUN-019): Der Zustand endet sofort mit `limit`/`time`; das
    // Tool hält kooperativ an der nächsten `checkpoint()`-Stelle (`_finish`
    // → `_teardown` ruft `ctx.cancel()`).
    _limitTimer = Timer(limit ?? timeLimit, () {
      if (id == _runId && _state.isRunning) {
        _finish(
          RunState(
            RunPhase.error,
            error: AppException.limit(kind: LimitKind.time),
          ),
        );
      }
    });
    try {
      final result = fn(ctx);
      if (result is Stream<RunEvent>) {
        // ignore: cancel_subscriptions
        _sub = result.listen(
          (e) => _onEvent(id, e),
          onError: (Object e, StackTrace s) => _onEvent(id, _internal(e, s)),
          onDone: () {
            // Ein Strom ohne RunDone/RunError ist ein Fehler im Tool (RUN-005);
            // nach Abbruch ist der Lauf schon beendet und das Ereignis wird
            // ignoriert.
            _onEvent(id, _internal(StateError('Lauf ohne Ende beendet')));
          },
        );
      } else if (result is Future<Object>) {
        result.then(
          (v) => _onEvent(id, _asEvent(v)),
          onError: (Object e, StackTrace s) =>
              _onEvent(id, e is RunCancelled ? null : _internal(e, s)),
        );
      } else {
        _onEvent(id, _asEvent(result));
      }
    } on Object catch (e, s) {
      _onEvent(id, e is RunCancelled ? null : _internal(e, s));
    }
  }

  /// Bricht den laufenden Lauf ab: Zustand `cancelled`, kein Fehler, die
  /// Eingaben bleiben (RUN-015). Ein Teilergebnis gehört nicht zum neuen
  /// Zustand (`RunState.partial == null`, RUN-032).
  void cancel() {
    if (!_state.isRunning) return;
    _ctx?.cancel();
    _finish(const RunState(RunPhase.cancelled));
  }

  /// Zurück auf `idle` (z. B. Mitgliederwechsel): bricht ab und löscht das
  /// Ergebnis.
  void reset() {
    if (_state.isRunning) _record();
    _teardown();
    _runId++; // verspätete Ereignisse des alten Laufs verwerfen
    _started = null;
    _set(const RunState(RunPhase.idle));
  }

  /// Tab schließen: Lauf abbrechen und Ressourcen freigeben (RUN-017).
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _teardown();
    _runId++;
    _states.close();
  }

  // -- intern ---------------------------------------------------------------

  RunEvent _asEvent(Object value) => switch (value) {
    RunEvent e => e,
    Ok<ToolOutput>(value: final output) => RunDone(output),
    Err<ToolOutput>(:final error) => RunError(error),
    ToolOutput output => RunDone(output),
    _ => _internal(
      StateError('Unzulässiger Rückgabewert: ${value.runtimeType}'),
    ),
  };

  RunError _internal(Object cause, [StackTrace? stack]) => RunError(
    const AppException('error_internal', kind: ErrorKind.internal),
    cause: cause,
    stack: stack,
  );

  void _onEvent(int id, RunEvent? e) {
    if (e == null) return; // RunCancelled: der Abbruch hat den Zustand gesetzt
    if (id != _runId || _state.isFinished) return; // alter/fertiger Lauf
    switch (e) {
      case RunProgress():
        _set(_state._copyWith(progress: e));
      case RunPartial(:final output):
        _set(_state._copyWith(partial: output));
      case RunDone(:final output):
        _finish(RunState(RunPhase.done, output: output));
      case RunError(:final error, :final cause, :final stack):
        if (cause != null) onInternalError?.call(cause, stack);
        _finish(RunState(RunPhase.error, error: error));
    }
  }

  void _finish(RunState state) {
    _record();
    _teardown();
    _set(state);
  }

  void _record() {
    if (_started != null) {
      _durations.add(elapsed);
      if (_durations.length > 10) _durations.removeAt(0);
    }
    _started = null;
  }

  void _teardown() {
    _timer?.cancel();
    _timer = null;
    _limitTimer?.cancel();
    _limitTimer = null;
    final sub = _sub;
    _sub = null;
    if (sub != null) unawaited(sub.cancel());
    _ctx?.cancel(); // Vorgänger kooperativ beenden
  }

  void _set(RunState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }
}

// ------------------------------------------------------------------ Sitzung

/// Ein Lauf mit Eingabewerten: Der Rahmen kennt die Werte, `RunFunction` nicht.
typedef ValuesRunFunction = FutureOr<Object> Function(
  Map<String, Object?> values,
  RunContext ctx,
);

/// Eine Tool-Sitzung (ein Tab): besitzt Controller, Werte und Betriebsart.
///
/// - `auto`: Eingabeänderung → 250 ms entprellt → Lauf; neue Eingabe bricht
///   den laufenden Lauf ab (RUN-021).
/// - `manual`: Eingabeänderung → nur `stale` (RUN-022); gerechnet wird bei
///   [runNow].
/// - Unter `auto` schaltet [shouldSwitchToManual] **diese Sitzung** auf
///   `manual` um, nicht die Definition und nicht dauerhaft. Ein Zurückschalten
///   auf live gibt es nicht (RUN-024, Q-33: entschieden „nein“).
class ToolSession {
  ToolSession(
    this._fn, {
    RunMode runMode = RunMode.auto,
    RunController? controller,
    this.debounce = liveDebounce,
  }) : controller = controller ?? RunController(),
       mode = runMode {
    _sub = this.controller.states.listen(_onState);
  }

  final ValuesRunFunction _fn;
  final RunController controller;
  final Duration debounce;

  /// Aktuelle Betriebsart der Sitzung.
  RunMode mode;

  /// `true`, wenn die Sitzung unter `auto` selbst auf `manual` gewechselt ist
  /// (der Rahmen zeigt dann einen Hinweis, RUN-024).
  bool switchedToManual = false;

  /// `manual`: Eingabe seit dem letzten Lauf geändert (Ergebnis „veraltet“).
  bool stale = false;

  Map<String, Object?> values = const {};
  Timer? _debounce;
  StreamSubscription<RunState>? _sub;

  /// Neue Eingabewerte. Je nach Betriebsart: entprellter Lauf oder `stale`.
  void inputChanged(Map<String, Object?> newValues) {
    values = newValues;
    if (mode == RunMode.auto) {
      controller.cancel(); // jede neue Eingabe bricht den Lauf ab (RUN-021)
      _debounce?.cancel();
      _debounce = Timer(debounce, runNow);
    } else {
      stale = true;
    }
  }

  /// Rechnet jetzt mit den aktuellen Werten (Button „Berechnen“ oder live).
  void runNow() {
    _debounce?.cancel();
    _debounce = null;
    stale = false;
    final snapshot = values;
    controller.start((ctx) => _fn(snapshot, ctx));
  }

  /// Bricht einen laufenden Lauf ab; die Eingaben bleiben.
  void cancel() => controller.cancel();

  /// Leere Eingabe: wartenden Lauf verwerfen, laufenden abbrechen, Ergebnis
  /// löschen (zurück auf `idle`). Unter `manual` entfällt auch „veraltet“.
  /// So erscheint bei gelöschtem Text kein Fehler wie „Feld fehlt“.
  void clear() {
    _debounce?.cancel();
    _debounce = null;
    stale = false;
    controller.reset();
  }

  /// Tab schließen: alles abbrechen und entsorgen (RUN-017).
  void dispose() {
    _debounce?.cancel();
    _sub?.cancel();
    controller.dispose();
  }

  void _onState(RunState s) {
    if (mode != RunMode.auto) return;
    if (!s.isFinished && s.phase != RunPhase.runningVisible) return;
    // Ein sichtbarer Lauf ist mindestens `visibleAfter` lang: als Untergrenze
    // zählt er schon vor dem Ende mit.
    final seen = s.phase == RunPhase.runningVisible
        ? [...controller.durations, controller.visibleAfter]
        : controller.durations;
    if (shouldSwitchToManual(seen)) {
      mode = RunMode.manual;
      switchedToManual = true;
      if (_debounce?.isActive ?? false) {
        _debounce!.cancel(); // wartende Eingabe wird zu „veraltet“
        stale = true;
      }
    }
  }
}
