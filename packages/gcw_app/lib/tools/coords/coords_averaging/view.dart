/// View des Tools `coords_averaging` (`CustomBody`, ADR-0047/0051): über dem
/// Textfeld ein Knopf, der laufend den eigenen Standort misst.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/location_port.dart';
import '../../../src/tokens.dart';
import '../../../src/views/tool_view.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const CoordsAveragingView();

final class CoordsAveragingView extends ToolViewBuilder {
  const CoordsAveragingView();

  @override
  Widget? build(BuildContext context, ToolViewController c) => Column(
    key: const ValueKey('view.coords_averaging'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _MeasureButton(c),
      const SizedBox(height: GcwMetrics.space8),
      c.field('measurements'),
      for (final field in c.form.visibleFields.skip(1)) c.field(field.id),
    ],
  );
}

/// Schreibt jede Messung als Zeile in das Feld `measurements`. Nur ob gerade
/// gemessen wird, steht hier: Nach einem Neustart misst die App nicht weiter.
class _MeasureButton extends StatefulWidget {
  const _MeasureButton(this.controller);

  final ToolViewController controller;

  @override
  State<_MeasureButton> createState() => _MeasureButtonState();
}

class _MeasureButtonState extends State<_MeasureButton> {
  StreamSubscription<LocationReading>? _readings;
  bool _waiting = false;
  LocationProblem? _problem;

  @override
  void dispose() {
    _readings?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_readings != null) return _stop();
    setState(() {
      _problem = null;
      _waiting = true;
      _readings = widget.controller.location.readings().listen(
        _add,
        onError: (Object error) => _stop(
          error is LocationException ? error.problem : LocationProblem.failed,
        ),
        onDone: _stop,
        cancelOnError: true,
      );
    });
  }

  void _stop([LocationProblem? problem]) {
    _readings?.cancel();
    if (!mounted) return;
    setState(() {
      _readings = null;
      _waiting = false;
      _problem = problem ?? _problem;
    });
  }

  void _add(LocationReading reading) {
    final (:point, :accuracy) = reading;
    final before = '${widget.controller.values['measurements'] ?? ''}'
        .trimRight();
    final line =
        '${point.latitude.toStringAsFixed(7)}, '
        '${point.longitude.toStringAsFixed(7)}; ${accuracy.toStringAsFixed(1)}';
    widget.controller.setValue(
      'measurements',
      before.isEmpty ? line : '$before\n$line',
    );
    if (_waiting) setState(() => _waiting = false);
  }

  @override
  Widget build(BuildContext context) {
    final running = _readings != null;
    final locale = widget.controller.locale;
    final note = _waiting ? 'waiting' : _problem?.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton.icon(
          key: const ValueKey('coords_averaging.measure'),
          onPressed: _toggle,
          icon: Icon(running ? Icons.stop : Icons.my_location),
          label: Text(
            tr(locale, 'coords_averaging.${running ? 'stop' : 'start'}'),
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: GcwMetrics.space8),
          Semantics(
            liveRegion: true,
            child: Text(tr(locale, 'coords_averaging.$note')),
          ),
        ],
      ],
    );
  }
}
