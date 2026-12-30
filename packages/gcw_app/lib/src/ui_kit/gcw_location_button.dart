/// `GcwLocationButton`: übernimmt einmal den eigenen Standort (COMP-008).
library;

import 'dart:async';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../location_port.dart';
import '../tokens.dart';

class GcwLocationButton extends StatefulWidget {
  const GcwLocationButton({
    super.key,
    required this.location,
    required this.locale,
    required this.onLocated,
  });

  final LocationPort location;
  final String locale;
  final ValueChanged<Coordinate> onLocated;

  /// So genau, in Metern, genügt eine Messung sofort.
  static const goodAccuracy = 20.0;

  /// So lange darf es nach der ersten Messung noch genauer werden.
  static const refining = Duration(seconds: 10);

  /// Kommt so lange keine Messung, gibt der Knopf auf. Die Zeit reicht auch
  /// für die Frage nach der Erlaubnis.
  static const patience = Duration(minutes: 1);

  @override
  State<GcwLocationButton> createState() => _GcwLocationButtonState();
}

class _GcwLocationButtonState extends State<GcwLocationButton> {
  StreamSubscription<LocationReading>? _readings;
  Timer? _timer;
  LocationReading? _best;

  @override
  void dispose() {
    _timer?.cancel();
    _readings?.cancel();
    super.dispose();
  }

  void _start() => setState(() {
    _best = null;
    _timer = Timer(GcwLocationButton.patience, _finish);
    _readings = widget.location.readings().listen(
      _read,
      onError: (Object error) => _fail(
        error is LocationException ? error.problem : LocationProblem.failed,
      ),
      onDone: _finish,
      cancelOnError: true,
    );
  });

  void _stop() {
    _timer?.cancel();
    _readings?.cancel();
    setState(() => _readings = _timer = null);
  }

  void _read(LocationReading reading) {
    final best = _best;
    if (best == null) {
      _timer?.cancel();
      _timer = Timer(GcwLocationButton.refining, _finish);
    }
    if (best == null || reading.accuracy < best.accuracy) _best = reading;
    if (reading.accuracy <= GcwLocationButton.goodAccuracy) _finish();
  }

  void _finish() {
    if (_best case final best?) {
      _stop();
      widget.onLocated(best.point);
      if (best.accuracy > GcwLocationButton.goodAccuracy) {
        _say('coord.location_rough', meters: best.accuracy);
      }
    } else {
      _fail(LocationProblem.failed);
    }
  }

  void _fail(LocationProblem problem) {
    _stop();
    _say(switch (problem) {
      LocationProblem.denied => 'coord.location_denied',
      LocationProblem.off => 'coord.location_off',
      LocationProblem.failed => 'coord.location_failed',
    });
  }

  void _say(String key, {double meters = 0}) =>
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            tr(widget.locale, key).replaceAll('{meters}', '${meters.round()}'),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final locating = _readings != null;
    return IconButton(
      tooltip: tr(
        widget.locale,
        locating ? 'coord.location_cancel' : 'coord.location',
      ),
      icon: locating
          ? const SizedBox.square(
              dimension: GcwMetrics.space24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.my_location),
      onPressed: locating ? _stop : _start,
    );
  }
}
