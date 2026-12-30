/// Die zentrale Lauf- und Ergebnisfläche (ADR-0044, RUN-025–027).
///
/// **Eine** Darstellung für jedes Tool: inline im Ergebnisbereich, kein Dialog.
/// Tools haben keine eigene Fortschrittsanzeige (RUN-025). Das Widget kennt
/// weder Tool noch Controller; es bekommt den [RunState] der Sitzung und die
/// Betriebsart und meldet nur „Berechnen“ und „Abbrechen“ nach oben.
///
/// | Zustand           | Darstellung                                          |
/// |-------------------|------------------------------------------------------|
/// | `idle`            | leerer Hinweis; bei `manual` der Knopf „Berechnen“   |
/// | `running` (<500ms)| nichts Neues, das alte Ergebnis bleibt               |
/// | `runningVisible`  | Balken (bestimmt/unbestimmt) + „Abbrechen“, Teilergebnis |
/// | `done`            | Ergebnis                                             |
/// | `error`           | Fehler (die UI entscheidet, hier eine Karte)         |
/// | `cancelled`       | wie `idle`, aber ohne Flackern bei Live-Eingabe      |
/// | `stale`           | altes Ergebnis abgedimmt + „veraltet“ + Knopf        |
///
/// Flutter-Begriffe für Einsteiger:
/// - `StatefulWidget` nur, weil das Widget sich das **zuletzt gezeigte**
///   Ergebnis merkt: Beim Start eines neuen Laufs hat der `RunState` noch kein
///   Ergebnis, die Fläche soll aber nicht leer flackern.
/// - `LinearProgressIndicator(value: null)` ist der unbestimmte Balken.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'result_opener.dart';
import 'l10n.dart';
import 'result_view.dart';
import 'services.dart' show FileSaver;
import 'tokens.dart';

class GcwRunArea extends StatefulWidget {
  const GcwRunArea({
    super.key,
    required this.state,
    required this.mode,
    required this.stale,
    required this.switchedToManual,
    required this.onRun,
    required this.onCancel,
    required this.locale,
    required this.clipboard,
    required this.saveFile,
    this.coordinateFormat,
    this.ellipsoid = Ellipsoid.wgs84,
    this.onOpenMap,
    this.opener,
    this.outputBuilder,
    this.actions = const [],
  });

  /// Eigene Ausgabe-View (`CustomBody`, ADR-0047): bekommt das gezeigte
  /// Ergebnis; `null` zurück = Standarddarstellung.
  final Widget? Function(ToolOutput output)? outputBuilder;

  /// Angebotene Tool→Tool-Aktionen zum Ergebnis (NAV-023), schon gefiltert.
  /// Sie erscheinen unter dem Ergebnis, solange es nicht veraltet ist.
  final List<Widget> actions;

  /// Aktueller Stand des `RunController`.
  final RunState state;

  /// Betriebsart der **Sitzung** (kann von `auto` auf `manual` gewechselt sein).
  final RunMode mode;

  /// `manual`: Eingabe seit dem letzten Lauf geändert (ToolSession.stale).
  final bool stale;

  /// Die Sitzung ist selbst auf `manual` gewechselt (RUN-024): Hinweis zeigen.
  final bool switchedToManual;

  /// „Berechnen“ (nur unter `manual`).
  final VoidCallback onRun;

  /// „Abbrechen“ (nur während `runningVisible`).
  final VoidCallback onCancel;

  final String locale;
  final ClipboardService clipboard;

  /// Für den Speichern-Knopf des Ergebnisses.
  final FileSaver saveFile;

  /// Standardformat des Nutzers für Koordinaten im Ergebnis.
  final CoordinateFormatInfo? coordinateFormat;

  /// Womit gerechnet wurde; Formate wie UTM brauchen es zum Schreiben.
  final Ellipsoid ellipsoid;

  /// Öffnet eine Karte des Ergebnisses.
  final ValueChanged<MapScene>? onOpenMap;

  /// Öffnet Dateien des Ergebnisses in anderen Tools.
  final ResultOpener? opener;

  @override
  State<GcwRunArea> createState() => _GcwRunAreaState();
}

class _GcwRunAreaState extends State<GcwRunArea> {
  /// Zuletzt gezeigtes Ergebnis bzw. Fehler (überlebt `running`).
  ToolOutput? _output;
  AppException? _error;

  /// Nutzer hat selbst abgebrochen → Fläche leeren (RUN-026), nicht flackern.
  bool _userCancelled = false;

  @override
  void initState() {
    super.initState();
    _remember(widget.state);
  }

  @override
  void didUpdateWidget(GcwRunArea old) {
    super.didUpdateWidget(old);
    _remember(widget.state);
  }

  void _remember(RunState s) {
    switch (s.phase) {
      case RunPhase.done:
        _output = s.output;
        _error = null;
        _userCancelled = false;
      case RunPhase.error:
        _output = null;
        _error = s.error;
        _userCancelled = false;
      case RunPhase.idle:
        _output = null;
        _error = null;
        _userCancelled = false;
      case RunPhase.cancelled:
        if (_userCancelled) {
          _output = null;
          _error = null;
        }
      case RunPhase.running || RunPhase.runningVisible:
        break; // das alte Ergebnis bleibt
    }
  }

  void _cancel() {
    _userCancelled = true;
    widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final locale = widget.locale;
    final manual = widget.mode == RunMode.manual;
    final visible = s.phase == RunPhase.runningVisible;
    final showStale = manual && widget.stale && !s.isRunning;
    final shownOutput = visible ? (s.partial ?? _output) : _output;
    final shownError = visible ? null : _error;

    final custom = shownOutput != null && shownError == null
        ? widget.outputBuilder?.call(shownOutput)
        : null;
    Widget result =
        custom ??
        GcwResultView(
          locale: locale,
          output: shownOutput,
          error: shownError,
          clipboard: widget.clipboard,
          saveFile: widget.saveFile,
          coordinateFormat: widget.coordinateFormat,
          ellipsoid: widget.ellipsoid,
          onOpenMap: widget.onOpenMap,
          opener: widget.opener,
        );
    if (showStale && (shownOutput != null || shownError != null)) {
      // Abgedimmt, aber lesbar und kopierbar (Kontrast bleibt über 3:1).
      result = Opacity(opacity: 0.6, child: result);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.switchedToManual)
          _Notice(
            key: const ValueKey('run.switched'),
            icon: Icons.timelapse,
            text: tr(locale, 'run_switched_manual'),
          ),
        if (manual) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              key: const ValueKey('run'),
              // Während eines Laufs wäre ein zweiter Start ein Neustart
              // (RUN-014); der Knopf bleibt aber bedienbar.
              onPressed: widget.onRun,
              icon: const Icon(Icons.play_arrow),
              label: Text(tr(locale, 'run')),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
        ],
        if (visible) ...[
          _Progress(progress: s.progress, onCancel: _cancel, locale: locale),
          const SizedBox(height: GcwMetrics.space8),
        ],
        if (showStale && (shownOutput != null || shownError != null))
          Padding(
            padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
            child: Text(
              tr(locale, 'run_stale'),
              key: const ValueKey('run.stale'),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        result,
        if (shownOutput != null &&
            shownError == null &&
            !showStale &&
            widget.actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: GcwMetrics.space8),
            child: Wrap(
              spacing: GcwMetrics.space8,
              runSpacing: GcwMetrics.space8,
              children: widget.actions,
            ),
          ),
      ],
    );
  }
}

/// Fortschrittskarte: Balken, Zähler, „Abbrechen“. Spalte statt Zeile, damit
/// nichts überläuft (Textskala 3.0, 360 dp).
class _Progress extends StatelessWidget {
  const _Progress({
    required this.progress,
    required this.onCancel,
    required this.locale,
  });

  final RunProgress? progress;
  final VoidCallback onCancel;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final done = progress?.done ?? 0;
    final total = progress?.total;
    // `total == null` → unbestimmter Balken (RUN-027).
    final value = total == null || total <= 0
        ? null
        : (done / total).clamp(0.0, 1.0);
    final text = total == null
        ? (done > 0 ? '$done' : '')
        : '$done / $total · ${((value ?? 0) * 100).round()} %';
    return Card(
      key: const ValueKey('run.progress'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: value,
              minHeight: 8,
              semanticsLabel: tr(locale, 'run_working'),
            ),
            if (text.isNotEmpty) ...[
              const SizedBox(height: GcwMetrics.space8),
              Text(text),
            ],
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const ValueKey('cancel'),
                onPressed: onCancel,
                child: Text(tr(locale, 'cancel')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kleiner Hinweis (Auto→Manuell, RUN-024). Einfach gehalten; ein zentrales
/// `GcwNotice` kommt mit dem UI-Kit.
class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
    child: Card(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(width: GcwMetrics.space8),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    ),
  );
}
