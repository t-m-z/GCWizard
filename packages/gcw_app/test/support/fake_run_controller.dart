// Ein skriptbarer Lauf für UI-Tests (TEST-032, ADR-0044).
//
// Widget-Tests brauchen weder Isolates noch echte Zeit: Der Test sagt, welcher
// Zustand gerade gilt (`emit`, `becomeVisible`), die Oberfläche zeigt ihn. Die
// echte Zeitlogik (500 ms, Abbruch, neuester Lauf) prüft der Kern mit
// `fake_async` (TEST-031), nicht dieser Fake.
import 'dart:async';

import 'package:gcw_core/gcw_core.dart';

/// Ersetzt den `RunController` einer `ToolSession`. `start` führt die
/// übergebene Funktion **nicht** aus, es zählt nur und wechselt auf `running`.
class FakeRunController implements RunController {
  FakeRunController({this.visibleAfter = runVisibleAfter});

  final _controller = StreamController<RunState>.broadcast();
  RunState _state = const RunState(RunPhase.idle);
  RunProgress? _progress;
  ToolOutput? _partial;

  /// Wie oft gestartet, abgebrochen, zurückgesetzt wurde.
  int startCount = 0;
  int cancelCount = 0;
  int resetCount = 0;
  bool disposed = false;

  /// Laufzeiten, die die `ToolSession` für `shouldSwitchToManual` liest.
  final List<Duration> fakeDurations = [];

  // -- Skript für den Test ---------------------------------------------------

  /// Schickt ein Ereignis, als käme es vom Tool.
  void emit(RunEvent event) {
    switch (event) {
      case RunProgress():
        _progress = event;
        _set(RunState(_state.phase, progress: _progress, partial: _partial));
      case RunPartial(:final output):
        _partial = output;
        _set(RunState(_state.phase, progress: _progress, partial: output));
      case RunDone(:final output):
        _set(RunState(RunPhase.done, output: output));
      case RunError(:final error):
        _set(RunState(RunPhase.error, error: error));
    }
  }

  /// Der Lauf ist ≥ 500 ms alt: Fortschritt und „Abbrechen“ erscheinen.
  void becomeVisible() => _set(
    RunState(RunPhase.runningVisible, progress: _progress, partial: _partial),
  );

  // -- RunController ---------------------------------------------------------

  @override
  final Duration visibleAfter;

  @override
  AssetSource? get assets => null;
  @override
  Catalogs get catalogs => const Catalogs();
  @override
  Duration get timeLimit => defaultTimeLimit;
  @override
  Duration get slice => checkpointSlice;
  @override
  void Function(Object cause, StackTrace? stack)? get onInternalError => null;
  @override
  Duration get elapsed => Duration.zero;

  @override
  RunState get state => _state;
  @override
  Stream<RunState> get states => _controller.stream;
  @override
  List<Duration> get durations => List.unmodifiable(fakeDurations);

  @override
  void start(RunFunction fn, {Duration? limit}) {
    startCount++;
    _progress = null;
    _partial = null;
    _set(const RunState(RunPhase.running));
  }

  @override
  void cancel() {
    if (!_state.isRunning) return;
    cancelCount++;
    _set(const RunState(RunPhase.cancelled));
  }

  @override
  void reset() {
    resetCount++;
    _progress = null;
    _partial = null;
    if (_state.phase != RunPhase.idle) _set(const RunState(RunPhase.idle));
  }

  @override
  void dispose() {
    if (disposed) return;
    disposed = true;
    if (_state.isRunning)
      cancelCount++; // wie der echte: Lauf kooperativ beenden
    unawaited(_controller.close());
  }

  void _set(RunState state) {
    _state = state;
    if (!_controller.isClosed) _controller.add(state);
  }
}

/// Eine Sitzung mit Fake-Controller. [mode] ist die Startbetriebsart.
ToolSession fakeSession(
  FakeRunController controller, {
  RunMode mode = RunMode.auto,
}) => ToolSession(
  (values, ctx) => const RunDone(TextOutput('x')),
  runMode: mode,
  controller: controller,
);
